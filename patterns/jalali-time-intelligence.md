---
title: Jalali (Shamsi / Persian) Time Intelligence in DAX
description: DAX measures for month to date, year to date, previous month and previous year in the Persian (Jalali, Shamsi) calendar in Power BI, with incomplete and unequal months handled.
---

# Jalali (Shamsi) time intelligence in DAX

`TOTALMTD`, `DATEADD` and `SAMEPERIODLASTYEAR` on a date column follow the Gregorian calendar.
In a report by Persian month they give wrong numbers without any error: the "month to date" starts on
1 January, not on 1 Dey. These measures use columns of the date table instead, so they work
with the Persian calendar, and with any other custom calendar.

**On this page:**
[Columns you need](#columns-you-need) ·
[Method 1](#method-1-month-to-date-and-year-to-date) ·
[Method 2](#method-2-previous-month-and-previous-year) ·
[No Jalali columns yet?](#no-jalali-columns-yet) ·
[Good to know](#good-to-know)

## Columns you need

| Column in `'Date'` | Example for 2025-08-14 | Purpose |
|---|---|---|
| `[Date]` | 2025-08-14 | One row per day, related to the fact table |
| `[Jalali Year]` | 1404 | |
| `[Jalali Month]` | 5 | 1 = Farvardin … 12 = Esfand |
| `[Jalali Day]` | 23 | Day of the month |
| `[Jalali Month Index]` | 16853 | `Jalali Year * 12 + Jalali Month` |

`[Jalali Month Index]` goes up by exactly 1 every month, also from Esfand to Farvardin. The previous
month is always `index - 1` and the same month last year is always `index - 12`.

The [Shamsi calendar for Power Query](https://github.com/MostafaTabiefar/Shamsi-Persian-Calendar-in-Power-Query)
creates a full date table with the year, month and day columns. Add the index as a calculated column. If you have
no such table, see [No Jalali columns yet?](#no-jalali-columns-yet)

---

## Method 1: Month to date and year to date

```dax
Sales Jalali MTD =
VAR LastVisibleDate   = MAX ( 'Date'[Date] )
VAR CurrentMonthIndex = MAX ( 'Date'[Jalali Month Index] )
VAR LastDateWithSales = CALCULATE ( MAX ( Sales[Date] ), REMOVEFILTERS () )
RETURN
    IF (
        MIN ( 'Date'[Date] ) <= LastDateWithSales,    -- no flat line in the future
        CALCULATE (
            [Sales Amount],
            REMOVEFILTERS ( 'Date' ),
            'Date'[Jalali Month Index] = CurrentMonthIndex,
            'Date'[Date] <= LastVisibleDate
        )
    )
```

```dax
Sales Jalali YTD =
VAR LastVisibleDate   = MAX ( 'Date'[Date] )
VAR CurrentYear       = MAX ( 'Date'[Jalali Year] )
VAR LastDateWithSales = CALCULATE ( MAX ( Sales[Date] ), REMOVEFILTERS () )
RETURN
    IF (
        MIN ( 'Date'[Date] ) <= LastDateWithSales,
        CALCULATE (
            [Sales Amount],
            REMOVEFILTERS ( 'Date' ),
            'Date'[Jalali Year] = CurrentYear,
            'Date'[Date] <= LastVisibleDate
        )
    )
```

## Method 2: Previous month and previous year

One pattern for both: `MonthOffset` is `1` for the previous month and `12` for the same month last year.

```dax
Sales Previous Jalali Year =
VAR MonthOffset       = 12    -- 1 = previous month, 12 = same month last year
VAR LastDateWithSales = CALCULATE ( MAX ( Sales[Date] ), REMOVEFILTERS () )
RETURN
    SUMX (
        VALUES ( 'Date'[Jalali Month Index] ),
        VAR MonthIndex = 'Date'[Jalali Month Index]
        VAR ElapsedDays =
            CALCULATETABLE (
                VALUES ( 'Date'[Jalali Day] ),
                KEEPFILTERS ( 'Date'[Date] <= LastDateWithSales )
            )
        VAR DaysInMonth =
            CALCULATE (
                COUNTROWS ( 'Date' ),
                REMOVEFILTERS ( 'Date' ),
                'Date'[Jalali Month Index] = MonthIndex
            )
        RETURN
            IF (
                COUNTROWS ( ElapsedDays ) = DaysInMonth,
                -- a complete month: compare with the complete other month
                CALCULATE (
                    [Sales Amount],
                    REMOVEFILTERS ( 'Date' ),
                    'Date'[Jalali Month Index] = MonthIndex - MonthOffset
                ),
                -- an incomplete month or selected days: compare the same day numbers
                CALCULATE (
                    [Sales Amount],
                    REMOVEFILTERS ( 'Date' ),
                    'Date'[Jalali Month Index] = MonthIndex - MonthOffset,
                    ElapsedDays
                )
            )
    )
```

**Result** for 1404, with the last sale on 23 Mordad (2025-08-14):

| Jalali month | Sales Amount | Jalali YTD | Previous month | Previous year |
|---|---:|---:|---:|---:|
| 1 Farvardin | 43,820 | 43,820 | 46,500 | 28,940 |
| 2 Ordibehesht | 46,500 | 90,320 | 43,820 | 26,950 |
| 3 Khordad | 47,400 | 137,720 | 46,500 | 31,370 |
| 4 Tir | 46,860 | 184,580 | 47,400 | 26,770 |
| 5 Mordad (23 days) | 35,920 | 220,500 | 32,640 (1–23 Tir) | 22,050 (1–23 Mordad 1403) |
| 6 Shahrivar | *(blank)* | *(blank)* | *(blank)* | *(blank)* |
| **Total 1404** | 220,500 | 220,500 | 216,860 | 136,080 |

**Why the `IF`:** Persian months have 31, 30 or 29 days. Mehr has 30 days and Shahrivar has 31.
If the measure always compared the same day numbers, a complete Mehr would lose the last day of Shahrivar.
Esfand has 30 days in a leap year such as 1403 and 29 days in other years.

`SUMX` calculates each month separately and adds the results, so the total row is correct too.

For the growth percentage, use [Growth %](year-over-year.md#method-3-growth-) with
`[Sales Amount]` and `[Sales Previous Jalali Year]`.

---

## No Jalali columns yet?

You can calculate them in DAX from a small table with the first day of each Persian year (Nowruz).
Add one row per year that your data needs, including the year in which your date table starts.

```dax
-- Calculated table
Nowruz =
DATATABLE (
    "Jalali Year", INTEGER,
    "First Day", DATETIME,
    {
        { 1402, "2023-03-21" },
        { 1403, "2024-03-20" },
        { 1404, "2025-03-21" },
        { 1405, "2026-03-21" }
    }
)
```

```dax
-- Calculated column in 'Date'
Jalali Year =
VAR CurrentDate = 'Date'[Date]
RETURN
    MAXX ( FILTER ( Nowruz, Nowruz[First Day] <= CurrentDate ), Nowruz[Jalali Year] )
```

```dax
-- Calculated column in 'Date'
Jalali Month =
VAR CurrentYear = 'Date'[Jalali Year]
VAR FirstDay    = MAXX ( FILTER ( Nowruz, Nowruz[Jalali Year] = CurrentYear ), Nowruz[First Day] )
VAR DayIndex    = INT ( 'Date'[Date] - FirstDay )    -- 0 = 1 Farvardin
RETURN
    IF (
        DayIndex < 186,                               -- months 1 to 6 have 31 days
        QUOTIENT ( DayIndex, 31 ) + 1,
        QUOTIENT ( DayIndex - 186, 30 ) + 7
    )
```

```dax
-- Calculated column in 'Date'
Jalali Day =
VAR CurrentYear = 'Date'[Jalali Year]
VAR FirstDay    = MAXX ( FILTER ( Nowruz, Nowruz[Jalali Year] = CurrentYear ), Nowruz[First Day] )
VAR DayIndex    = INT ( 'Date'[Date] - FirstDay )
RETURN
    IF ( DayIndex < 186, MOD ( DayIndex, 31 ), MOD ( DayIndex - 186, 30 ) ) + 1
```

```dax
-- Calculated column in 'Date'
Jalali Month Index =
'Date'[Jalali Year] * 12 + 'Date'[Jalali Month]
```

```dax
-- Calculated column in 'Date': 1 = Saturday ... 7 = Friday
Jalali Weekday =
MOD ( WEEKDAY ( 'Date'[Date], 1 ), 7 ) + 1
```

## Good to know

- **Sort the month name** by `[Jalali Month]`, or a year-month label by `[Jalali Month Index]`.
  Otherwise Aban comes before Farvardin.
- **"Today" in the Power BI service is UTC.** Between midnight and 03:30 in Iran, `NOW ()` still
  [returns yesterday](https://learn.microsoft.com/dax/now-function-dax). Use `NOW () + TIME ( 3, 30, 0 )`, or
  the last date with data as these measures do.
- **Calendar-based time intelligence** is a [preview feature](https://learn.microsoft.com/power-bi/transform-model/desktop-time-intelligence)
  of Power BI that lets functions such as `TOTALMTD` use a calendar that you define. The measures on this
  page do not need it, so they also work in Analysis Services.

---

[← All patterns](../README.md#patterns)
