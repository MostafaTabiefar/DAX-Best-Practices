<#
.SYNOPSIS
  Runs the DAX from the Markdown pages against the synthetic sample model and compares the results
  with tests/expected/*.csv. The code you copy from a page is the code that is tested.

.DESCRIPTION
  1. Every ```dax block that starts with "Name =" is read as a measure. Blocks that start with a
     "-- Calculated column" or "-- Calculated table" comment are already part of sample-model.bim.
  2. Each tests/queries/<name>.dax file holds the queries for the page with the same name.
  3. The results are compared with tests/expected/<name>.csv.

  Needs the ADOMD.NET client, which SSMS installs, and an engine: Analysis Services 2022 (or later),
  or a new blank file in Power BI Desktop (-Server localhost:<port>; DAX Studio shows the port).

.EXAMPLE
  .\tests\Test-Patterns.ps1 -Server localhost -Deploy     # create the sample database, then test
  .\tests\Test-Patterns.ps1 -Server localhost             # test again
  .\tests\Test-Patterns.ps1 -Server localhost -Update     # accept the current results as expected
#>
param(
    [Parameter(Mandatory)][string]$Server,
    [string]$Database = 'DaxPatterns',
    [string]$Only = '*',
    [switch]$Deploy,
    [switch]$Update,
    [string]$AdomdPath
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$utf8 = New-Object System.Text.UTF8Encoding $false

# ---- ADOMD.NET client ------------------------------------------------------------------------------
$typeName = 'Microsoft.AnalysisServices.AdomdClient.AdomdConnection'
if (-not $AdomdPath) {
    $null = [Reflection.Assembly]::LoadWithPartialName('Microsoft.AnalysisServices.AdomdClient')
    if (-not ($typeName -as [type])) {
        $ssms = "$env:ProgramFiles\Microsoft SQL Server Management Studio*", "${env:ProgramFiles(x86)}\Microsoft SQL Server Management Studio*"
        $dll = 'Microsoft.AnalysisServices.AdomdClient.dll'
        # The usual folders first: searching the whole SSMS folder can take more than a minute
        $found = Get-ChildItem ($ssms | ForEach-Object { "$_\Common7\IDE\$dll"; "$_\Release\Common7\IDE\$dll" }) -ErrorAction SilentlyContinue
        if (-not $found) { $found = Get-ChildItem $ssms -Recurse -Filter $dll -ErrorAction SilentlyContinue }
        $AdomdPath = $found | Select-Object -First 1 -ExpandProperty FullName
    }
}
if ($AdomdPath) { $null = [Reflection.Assembly]::LoadFrom($AdomdPath) }
if (-not ($typeName -as [type])) { throw 'ADOMD.NET not found. Install SSMS or pass -AdomdPath.' }

function Open-Connection([string]$ConnectionString) {
    $cn = New-Object Microsoft.AnalysisServices.AdomdClient.AdomdConnection $ConnectionString
    $cn.Open(); $cn
}

# ---- Deploy: "create" fails if the database exists, so it can never overwrite a real model -----------
if ($Deploy) {
    $bim = Get-Content -Raw -Encoding UTF8 "$PSScriptRoot\sample-model.bim" | ConvertFrom-Json
    $bim.name = $Database
    $cn = Open-Connection "Data Source=$Server"
    try {
        foreach ($tmsl in @(
                @{ create = @{ database = $bim } },
                @{ refresh = @{ type = 'full'; objects = @(@{ database = $Database }) } })) {
            $cmd = $cn.CreateCommand()
            $cmd.CommandText = $tmsl | ConvertTo-Json -Depth 50
            $null = $cmd.ExecuteNonQuery()
        }
    } finally { $cn.Close() }
    "Created database $Database on $Server"
}

# ---- Read the measures from the Markdown pages -----------------------------------------------------
function Get-PageMeasures([string]$Path) {
    $text = [IO.File]::ReadAllText($Path) -replace "`r", ''
    foreach ($m in [regex]::Matches($text, '(?ms)^```dax\n(.*?)^```')) {
        $code = $m.Groups[1].Value
        if ($code -match '^([A-Za-z%][^=\n\[\]'']*?) =(\s[\s\S]*)$') { [pscustomobject]@{ Name = $Matches[1]; Body = $Matches[2].TrimEnd() } }
    }
}

# Cells are written the same way on every machine. A blank is written as (blank), an empty string as "".
function Format-Cell($v) {
    if ($null -eq $v -or $v -is [DBNull]) { return '(blank)' }
    $inv = [Globalization.CultureInfo]::InvariantCulture
    if ($v -is [datetime]) { return $v.ToString('yyyy-MM-dd HH:mm:ss', $inv) }
    if ($v -is [double] -or $v -is [decimal]) { return ([math]::Round([double]$v, 6)).ToString('0.######', $inv) }
    if ($v -is [string]) { return '"' + $v.Replace('"', '""') + '"' }
    return [Convert]::ToString($v, $inv)
}

# ---- Run -------------------------------------------------------------------------------------------
$failed = 0
$cn = Open-Connection "Data Source=$Server;Catalog=$Database"
try {
    foreach ($file in Get-ChildItem "$PSScriptRoot\queries\*.dax" | Where-Object BaseName -like $Only) {
        $page = Get-ChildItem "$root\patterns\$($file.BaseName).md", "$root\guides\$($file.BaseName).md" -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $page) { "FAIL  $($file.BaseName): no page with this name"; $failed++; continue }

        # A measure defined in the query file replaces the one with the same name on the page (test inputs).
        $tests = [IO.File]::ReadAllText($file.FullName)
        $query = "DEFINE`n"
        foreach ($m in Get-PageMeasures $page.FullName) {
            if (-not $tests.Contains("MEASURE Sales[$($m.Name)]")) { $query += "MEASURE Sales[$($m.Name)] =$($m.Body)`n" }
        }
        $query += $tests

        $lines = New-Object Collections.Generic.List[string]
        try {
            $cmd = $cn.CreateCommand(); $cmd.CommandText = $query
            $reader = $cmd.ExecuteReader()
            do {
                $lines.Add((@(for ($i = 0; $i -lt $reader.FieldCount; $i++) { $reader.GetName($i) }) -join ','))
                while ($reader.Read()) { $lines.Add((@(for ($i = 0; $i -lt $reader.FieldCount; $i++) { Format-Cell $reader.GetValue($i) }) -join ',')) }
                $lines.Add('')
            } while ($reader.NextResult())
            $reader.Close()
        } catch {
            if ($reader -and -not $reader.IsClosed) { $reader.Close() }
            # The engine repeats the whole query in its message: keep only the part before it.
            $message = ($_.Exception.Message -split [regex]::Escape('(DEFINE'))[0]
            "FAIL  $($file.BaseName): $message"; $failed++; continue
        }

        $actual = ($lines -join "`n")
        $expectedPath = "$PSScriptRoot\expected\$($file.BaseName).csv"
        if ($Update) {
            $null = New-Item -ItemType Directory -Force (Split-Path $expectedPath)
            [IO.File]::WriteAllText($expectedPath, $actual, $utf8); "SAVED $($file.BaseName)"; continue
        }
        $expected = if (Test-Path $expectedPath) { [IO.File]::ReadAllText($expectedPath) -replace "`r", '' } else { '' }
        if ($actual -ceq $expected) { "OK    $($file.BaseName)" }
        else {
            "FAIL  $($file.BaseName): result differs from tests/expected/$($file.BaseName).csv"; $failed++
            Compare-Object ($expected -split "`n") ($actual -split "`n") | Select-Object -First 10 | ForEach-Object { "      $($_.SideIndicator) $($_.InputObject)" }
        }
    }
} finally { $cn.Close() }
if ($failed) { "$failed page(s) failed"; exit 1 } else { 'All pages passed' }
