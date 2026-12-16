---
title: Year over Year in DAX with an Incomplete Period
description: Compare this year with last year in Power BI over the same number of days. DAX patterns for YoY, YTD and growth % that handle incomplete months, blanks and negative values.
---

# Year over year, when the period is not finished

On 14 August, the standard year-over-year measure compares **14 days** of this August with
**31 days** of last August and reports a large drop that did not happen. The same error is in
the total of the current year. These patterns compare the same days on both sides.

**On this page:**
[Which method?](#which-method-should-i-use) ·
[Method 1](#method-1-last-year-same-days-only) ·
[Method 2](#method-2-year-to-date-against-last-year) ·
[Method 3](#method-3-growth-) ·
[Other periods](#other-periods) ·
[Good to know](#good-to-know)

## Which method should I use?

| You want to show | Method |
|---|---|
| Last year's value next to this year's value, by day, month or year | [1: same days last year](#method-1-last-year-same-days-only) |
| The running total of the year, this year and last year | [2: year to date](#method-2-year-to-date-against-last-year) |
| The change as a percentage | [3: growth %](#method-3-growth-), on top of Method 1 or 2 |

All of them need a date table with one row per day and no gaps, marked as a date table and
related to the fact table. For the Persian calendar, see
[Jalali time intelligence](jalali-time-intelligence.md).

---

## Method 1: Last year, same days only

```dax
Sales PY =
VAR LastDateWithSales = CALCULATE ( MAX ( Sales[Date] ), REMOVEFILTERS () )
VAR ElapsedDates =
    FILTER ( VALUES ( 'Date'[Date] ), 'Date'[Date] <= LastDateWithSales )
RETURN
    CALCULATE ( [Sales Amount], SAMEPERIODLASTYEAR ( ElapsedDates ) )
```

This is the usual measure, for comparison:

```dax
Sales PY (Full Period) =
CALCULATE ( [Sales Amount], SAMEPERIODLASTYEAR ( 'Date'[Date] ) )
```

**Result** for 2025. The last sale is on 14 August:

| Month | Sales Amount | Sales PY (Full Period) | Sales PY | Growth, full period | Growth, same days |
|---|---:|---:|---:|---:|---:|
| 2025-07 | 51,470 | 28,760 | 28,760 | 79.0% | 79.0% |
| 2025-08 | 20,770 | 29,260 | 12,930 | **−29.0%** | **60.6%** |
| 2025-09 | *(blank)* | 25,150 | *(blank)* | | |
| **Total 2025** | 341,430 | 339,660 | 211,300 | **0.5%** | **61.6%** |

**How it works:** `LastDateWithSales` is the last day with data in the whole model. Only the
dates up to that day are shifted back one year. Future months have no elapsed dates, so they stay blank.

> [!TIP]
> If the last day is loaded while it is still running, it is incomplete too. Leave it out
> with `'Date'[Date] < LastDateWithSales`, and do the same for the current period.

## Method 2: Year to date against last year

`TOTALYTD` repeats the last value for every future month, which draws a flat line to December.
The `IF` stops the line at the last month with data.

```dax
Sales YTD =
VAR LastDateWithSales = CALCULATE ( MAX ( Sales[Date] ), REMOVEFILTERS () )
RETURN
    IF (
        MIN ( 'Date'[Date] ) <= LastDateWithSales,
        CALCULATE ( [Sales Amount], DATESYTD ( 'Date'[Date] ) )
    )
```

```dax
Sales PYTD =
VAR LastDateWithSales = CALCULATE ( MAX ( Sales[Date] ), REMOVEFILTERS () )
VAR ElapsedYearToDate =
    FILTER ( DATESYTD ( 'Date'[Date] ), 'Date'[Date] <= LastDateWithSales )
RETURN
    IF (
        MIN ( 'Date'[Date] ) <= LastDateWithSales,
        CALCULATE ( [Sales Amount], SAMEPERIODLASTYEAR ( ElapsedYearToDate ) )
    )
```

| Month | `TOTALYTD` | Sales YTD | Sales PYTD |
|---|---:|---:|---:|
| 2025-06 | 269,190 | 269,190 | 169,610 |
| 2025-07 | 320,660 | 320,660 | 198,370 |
| 2025-08 | 341,430 | 341,430 | 211,300 |
| 2025-09 | 341,430 | *(blank)* | *(blank)* |
| 2025-12 | 341,430 | *(blank)* | *(blank)* |

For a fiscal year, pass its last day: `DATESYTD ( 'Date'[Date], "06-30" )`.

## Method 3: Growth %

```dax
Growth % =
VAR CurrentValue  = [Current Value]     -- for example [Sales Amount]
VAR PreviousValue = [Previous Value]    -- for example [Sales PY]
RETURN
    IF (
        NOT ISBLANK ( CurrentValue ) && PreviousValue > 0,
        DIVIDE ( CurrentValue - PreviousValue, PreviousValue )
    )
```

| Current | Previous | Result |
|---:|---:|---|
| `120` | `100` | `20%` |
| `80` | `100` | `-20%` |
| `-50` | `100` | `-150%` |
| *(blank)* | `100` | *(blank)* |
| `50` | *(blank)* | *(blank)* |
| `50` | `0` | *(blank)* |
| `50` | `-100` | *(blank)* |

**Why these rules:**

- **Current is blank → blank.** Otherwise every future month shows −100%.
  If a discontinued product should show −100%, use
  `COALESCE ( CurrentValue, 0 )` for closed periods only.
- **Previous is zero or blank → blank.** There is no growth rate from nothing. Label it "New" if
  readers ask.
- **Previous is negative → blank.** Going from −100 to 50 is an improvement, but the formula gives
  −150%. A percentage has no meaning here; show the difference, `CurrentValue - PreviousValue`.

---

## Other periods

| Compare with | Replace `SAMEPERIODLASTYEAR ( ElapsedDates )` with |
|---|---|
| Previous month | `DATEADD ( ElapsedDates, -1, MONTH )` |
| Previous quarter | `DATEADD ( ElapsedDates, -1, QUARTER )` |
| Same weekdays last year | `DATEADD ( ElapsedDates, -364, DAY )` |

The last one is useful in retail. The same date last year is a different weekday, so one of the
two periods can have an extra weekend. 364 days is exactly 52 weeks.

## Good to know

- **Use the date column of the date table**, not `Sales[Date]`, on the axis and in slicers.
- **Show both numbers.** A growth of 300% from a very small base is correct and still misleading.
- **Weeks have no built-in function in measures based on a date column.** Add a running week number to the
  date table and filter `Week Index - 1`, as the [Jalali page](jalali-time-intelligence.md) does
  for months.

---

[← All patterns](../README.md#patterns)
