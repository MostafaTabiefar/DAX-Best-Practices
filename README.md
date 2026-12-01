<div align="center">

# DAX Best Practices for Power BI

**Copy-paste DAX patterns for Power BI, with the edge cases already handled:
blanks, negative values, large numbers and rounding.**

[![Power BI](https://img.shields.io/badge/Power%20BI-DAX-F2C811?logo=powerbi&logoColor=black)](https://learn.microsoft.com/dax/)
[![Works with](https://img.shields.io/badge/works%20with-Analysis%20Services%20%C2%B7%20Fabric-0078D4)](https://learn.microsoft.com/dax/dax-overview)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen)](#contributing)

**English** · [فارسی](README.fa.md)

<img src="assets/social-preview.png" alt="DAX Best Practices: a duration measure turns 90061 seconds into 25:01:01, 360000 into 100:00:00 and keeps blanks blank" width="820">

</div>

---

## Patterns

| Pattern | What it solves | Methods |
|---|---|---|
| [**Convert a duration to hh:mm:ss**](patterns/duration-to-time-format.md) | Show seconds or minutes as `hh:mm:ss` or `d:hh:mm:ss`, including durations over 24 hours | 3 |

More patterns are coming. Have one in mind? [Suggest it](https://github.com/MostafaTabiefar/DAX-Best-Practices/issues/new).

## Why these patterns?

Many DAX answers online work for the sample value and fail in a real report.
Every pattern in this repository:

- **keeps blanks blank**, so visuals still hide rows without data;
- **handles the edge cases**: negative values, large values, decimals and floating-point rounding;
- **tells you which variant to use** and what its limits are;
- is **formatted and commented** so you can read it in Power BI Desktop.

## Example

Show a duration in seconds as `hh:mm:ss`, with no 24-hour limit
([full pattern and two other methods](patterns/duration-to-time-format.md)):

```dax
Duration as Text =
VAR InputSeconds = [Duration in Seconds]    -- replace with your measure
VAR TotalSeconds = ROUND ( InputSeconds, 0 )
VAR AbsSeconds   = ABS ( TotalSeconds )
VAR HoursPart    = QUOTIENT ( AbsSeconds, 3600 )
VAR MinutesPart  = QUOTIENT ( MOD ( AbsSeconds, 3600 ), 60 )
VAR SecondsPart  = MOD ( AbsSeconds, 60 )
RETURN
    IF (
        NOT ISBLANK ( InputSeconds ),
        IF ( TotalSeconds < 0, "-" )
            & FORMAT ( HoursPart, "00" ) & ":"
            & FORMAT ( MinutesPart, "00" ) & ":"
            & FORMAT ( SecondsPart, "00" )
    )
```

| Input (seconds) | `45` | `90061` | `360000` | `-75` | *(blank)* |
|---|---|---|---|---|---|
| **Result** | `00:00:45` | `25:01:01` | `100:00:00` | `-00:01:15` | *(blank)* |

## How to use a pattern

1. Open a pattern page and pick a method. Each page starts with a *Which method should I use?* table.
2. In Power BI Desktop, select **Home → New measure** and paste the DAX.
3. Replace the placeholder (for example `[Duration in Seconds]`) with your own measure or column.

The patterns use standard DAX, so they also work in Analysis Services tabular
models and Microsoft Fabric semantic models.

## Repository structure

```text
├── patterns/       One page per pattern: the problem, the DAX, examples and limits
├── assets/         Images
├── README.md       This file (English)
└── README.fa.md    Persian README
```

## Contributing

Corrections, edge cases and new patterns are welcome.

- **Found a bug?** Open an [issue](https://github.com/MostafaTabiefar/DAX-Best-Practices/issues) with the input value, the result you got and the result you expected.
- **Adding a pattern?** Add one Markdown file under [`patterns/`](patterns) in the same layout:
  a short problem statement, a *Which method* table, the DAX, an input → result table and known limits.
  Then add a row to the [Patterns](#patterns) table.

## Author

**Mostafa Tabiefar**

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Mostafa%20Tabiefar-0A66C2?logo=linkedin&logoColor=white)](https://linkedin.com/in/mostafa-tabiefar)
[![GitHub](https://img.shields.io/badge/GitHub-MostafaTabiefar-181717?logo=github)](https://github.com/MostafaTabiefar)

If these patterns saved you time, please give the repository a ⭐ so other Power BI developers can find it.

## License

Released under the [MIT License](LICENSE).
