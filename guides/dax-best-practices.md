---
title: 15 DAX Best Practices for Power BI (correct and fast measures)
description: A practical DAX checklist for Power BI and Analysis Services. Avoid wrong numbers and slow visuals, with before and after code and measured timings.
---

# 15 DAX best practices

Rules that prevent the most common problems in Power BI models: numbers that are wrong without an error, visuals that are slow,
and measures that nobody can read a year later. Each rule has an example that you can copy.

**On this page:**
[Checklist](#checklist) ·
[Correct numbers](#correct-numbers) (1–8) ·
[Fast visuals](#fast-visuals) (9–12) ·
[Readable measures](#readable-measures) (13–15) ·
[How to test a change](#how-to-test-a-change)

## Checklist

| # | Rule | Protects against |
|---|---|---|
| 1 | [Divide with `DIVIDE`](#1-divide-with-divide) | `Infinity` and `NaN` in visuals |
| 2 | [Divide the totals, do not average the ratios](#2-divide-the-totals-do-not-average-the-ratios) | Wrong averages |
| 3 | [Keep blank as blank](#3-keep-blank-as-blank) | Hundreds of empty rows |
| 4 | [Remember that blank equals zero](#4-remember-that-blank-equals-zero) | "No data" treated as 0 |
| 5 | [A variable does not change after it is calculated](#5-a-variable-does-not-change-after-it-is-calculated) | Comparisons that are always 0% |
| 6 | [Use `KEEPFILTERS` to respect the slicer](#6-use-keepfilters-to-respect-the-slicer) | The same number in every row |
| 7 | [Use a date table](#7-use-a-date-table) | Broken time intelligence |
| 8 | [Do not hide errors with `IFERROR`](#8-do-not-hide-errors-with-iferror) | Hidden data problems |
| 9 | [Filter columns, not tables](#9-filter-columns-not-tables) | Slow measures |
| 10 | [Keep `DIVIDE` out of large iterators](#10-keep-divide-out-of-large-iterators) | Slow measures |
| 11 | [Do not call a measure for every fact row](#11-do-not-call-a-measure-for-every-fact-row) | Very slow measures, wrong totals |
| 12 | [Do not calculate inside `SUMMARIZE`](#12-do-not-calculate-inside-summarize) | Slow visuals |
| 13 | [Use variables for steps](#13-use-variables-for-steps) | Unreadable code |
| 14 | [Write `Table[Column]` and `[Measure]`](#14-write-tablecolumn-and-measure) | Confusion |
| 15 | [Format with a format string, not with `FORMAT`](#15-format-with-a-format-string-not-with-format) | Text that cannot be sorted or charted |

---

## Correct numbers

### 1. Divide with `DIVIDE`

```dax
-- avoid: returns Infinity or NaN when there are no orders
[Sales Amount] / [Orders]

-- use
DIVIDE ( [Sales Amount], [Orders] )
```

`DIVIDE` returns BLANK when the denominator is zero or blank. If the denominator is a constant, such as `[Seconds] / 3600`, `/` is fine and
[faster](https://learn.microsoft.com/dax/best-practices/dax-divide-function-operator).

### 2. Divide the totals, do not average the ratios

```dax
Average Price (Avoid) =
AVERAGEX ( Sales, DIVIDE ( Sales[Amount], Sales[Quantity] ) )    -- every row has the same weight
```

```dax
Average Price =
DIVIDE ( SUM ( Sales[Amount] ), SUM ( Sales[Quantity] ) )        -- every unit has the same weight
```

With two order lines, 1 laptop for 1,200 and 99 cables for 990, the first returns **605** and the second **21.9** per unit. The same rule applies to conversion rates, margins and
achievement percentages: never average a column that is already a percentage.

### 3. Keep blank as blank

```dax
-- avoid
[Sales Amount] + 0
IF ( ISBLANK ( [Sales Amount] ), 0, [Sales Amount] )
```

Power BI hides rows in which all measures are blank. With `+ 0` nothing is blank, so the visual shows every combination of
product, customer and date, and has to calculate all of them. On the small sample model, a table of products by customer
grows from 155 to 216 rows. On a real model it can be millions.

If a card must show `0`, add the zero only in a separate measure for that card.

### 4. Remember that blank equals zero

| Expression | When `[Sales Amount]` is blank |
|---|---|
| `[Sales Amount] = 0` | `TRUE` |
| `[Sales Amount] == 0` | `FALSE` |
| `ISBLANK ( [Sales Amount] )` | `TRUE` |
| `[Sales Amount] < 100` | `TRUE` |

`=` converts blank to zero; `==` does not. A list of products "with sales under 100" therefore contains the products without any data.
If that is not what you want, add `NOT ISBLANK ( [Sales Amount] )`.

### 5. A variable does not change after it is calculated

```dax
Sales 2024 (Wrong) =
VAR CurrentSales = [Sales Amount]
RETURN
    CALCULATE ( CurrentSales, 'Date'[Year] = 2024 )    -- the filter has no effect
```

```dax
Sales 2024 =
CALCULATE ( [Sales Amount], 'Date'[Year] = 2024 )
```

A variable is a constant: it is calculated once, where it is defined. `CALCULATE` can change the filters of a *measure*, but not the value of a
variable. A growth measure written this way compares a value with itself and always returns 0%.

### 6. Use `KEEPFILTERS` to respect the slicer

```dax
Audio Sales (Overwrites) =
CALCULATE ( [Sales Amount], 'Product'[Category] = "Audio" )
```

```dax
Audio Sales =
CALCULATE ( [Sales Amount], KEEPFILTERS ( 'Product'[Category] = "Audio" ) )
```

| Category | Sales Amount | Audio Sales (Overwrites) | Audio Sales |
|---|---:|---:|---:|
| Accessories | 68,820 | 65,070 | *(blank)* |
| Audio | 65,070 | 65,070 | 65,070 |
| Computers | 547,200 | 65,070 | *(blank)* |

A filter in `CALCULATE` **replaces** the existing filter on the same column. `KEEPFILTERS` combines the two. Overwriting is right for a fixed
comparison ("compared with Audio"); in most other measures it is a mistake.

### 7. Use a date table

- One row per day, no gaps, from the first day of the first year to the last day of the last year.
- Mark it as a date table, and use its columns in slicers, axes and measures. Hide the date columns of the fact tables.
- Turn off **Auto date/time** (*Options → Data Load*). It creates a hidden date table for every date column.
- `TODAY ()` and `NOW ()` use the clock of the server. In the Power BI service
  [`NOW` is always UTC](https://learn.microsoft.com/dax/now-function-dax), so "today" can be yesterday for a part of the day.

Ready patterns: [year over year](../patterns/year-over-year.md), [moving average](../patterns/moving-average.md),
[Jalali calendar](../patterns/jalali-time-intelligence.md).

### 8. Do not hide errors with `IFERROR`

`IFERROR ( [Measure], 0 )` hides every problem, also the ones that you want to know about, such as a text value in a number column.
It can also [make the measure slower](https://learn.microsoft.com/dax/best-practices/dax-error-functions). Prevent the specific
error instead: `DIVIDE` for division, `SELECTEDVALUE` for a single value, and a correct data type in Power Query.

---

## Fast visuals

The timings on this page were measured on a synthetic table of 2 million rows in Analysis Services 2022 on a busy laptop: cache cleared before
each run, best of 3 runs, the same result for both versions. Look at the large differences; a difference of 20 or 30% can be noise. Your numbers
will be different, so measure on your own model.

### 9. Filter columns, not tables

```dax
-- avoid: the filter is the whole expanded Sales table
CALCULATE ( [Sales Amount], FILTER ( Sales, Sales[Quantity] = 3 ) )

-- use: the filter is one column
CALCULATE ( [Sales Amount], KEEPFILTERS ( Sales[Quantity] = 3 ) )
```

`KEEPFILTERS` keeps the filters that the reader already has on that column, as `FILTER ( Sales, … )` did.
`FILTER` is still needed when the condition contains a measure. Then filter a small table:
`FILTER ( VALUES ( 'Product'[Product] ), [Sales Amount] > 1000 )`.

| Visual | Table filter | Column filter |
|---|---:|---:|
| Card | 59 ms | 41 ms |
| By month | 292 ms | 219 ms |
| By day and type | 186 ms | 154 ms |

For a simple sum the gain is small. The cost of a table filter grows with the number of columns in the fact table and its related tables, and with
every measure that uses the result.

### 10. Keep `DIVIDE` out of large iterators

```dax
-- avoid: DIVIDE is evaluated by the slower formula engine, for every row
SUMX ( Sales, DIVIDE ( Sales[Amount], Sales[Quantity] ) )

-- use: remove the zeros first, then divide with /
CALCULATE (
    SUMX ( Sales, Sales[Amount] / Sales[Quantity] ),
    KEEPFILTERS ( Sales[Quantity] <> 0 )
)
```

| Visual | `DIVIDE` per row | `/` per row |
|---|---:|---:|
| Card | 1,352 ms | 214 ms |
| By month | 2,472 ms | 706 ms |
| By day and type | 1,444 ms | 700 ms |

The test table had no zeros, so `/` was measured without the filter.

This is an exception to [rule 1](#1-divide-with-divide) for rows of a large table. Between two measures, `DIVIDE` is still the right choice.

> [!NOTE]
> "Never use `IF` in an iterator" is common advice, but a simple `IF` was not a problem in our test.
> `SUMX ( Sales, IF ( Sales[Type] = 1, Sales[Units], -1 * Sales[Units] ) )` was as fast as two `CALCULATE`s (94 and 84 ms on a card,
> 714 and 738 ms by day and type). Measure before you rewrite it.

### 11. Do not call a measure for every fact row

```dax
-- avoid: one context transition per row
SUMX ( Sales, [Sales Amount] * 0.9 )

-- use: an expression on the columns of the row
SUMX ( Sales, Sales[Amount] * 0.9 )
```

A measure inside an iterator is always wrapped in `CALCULATE`, which turns the current row into a filter. On a fact table this is slow, and if two
rows are identical each of them returns the sum of both, so the **total is also wrong**. Iterating a short list, such as
`VALUES ( 'Product'[Product] )`, is fine.

On a card, `SUMX ( Sales, [Total Units] )` took **34,000 ms** and `SUM ( Sales[Units] )` took **71 ms**.

### 12. Do not calculate inside `SUMMARIZE`

```dax
-- avoid
MEDIANX (
    SUMMARIZE ( Sales, 'Date'[Date], "@Customers", DISTINCTCOUNT ( Sales[Customer Key] ) ),
    [@Customers]
)

-- use
MEDIANX (
    VALUES ( Sales[Date] ),
    CALCULATE ( DISTINCTCOUNT ( Sales[Customer Key] ) )
)
```

Use `SUMMARIZE` only to get the combinations that exist, and add calculations with `ADDCOLUMNS`:
`ADDCOLUMNS ( SUMMARIZE ( Sales, 'Product'[Category], 'Date'[Year] ), "@Sales", [Sales Amount] )`.

> [!WARNING]
> Use `VALUES ( Sales[Date] )` here, not `VALUES ( 'Date'[Date] )`. `AVERAGEX` skips blank days but `MEDIANX` **counts** them: the median of
> three blank days, 4 and 6 is blank. With the date table, the days without sales change the result.

| Visual | Inside `SUMMARIZE` | `VALUES` and `CALCULATE` |
|---|---:|---:|
| Card | 1,266 ms | 1,331 ms |
| By month | 1,690 ms | 1,380 ms |
| By day and type | more than 60 s (stopped) | 5,108 ms |

On a card there is no difference. The problem appears only in the detailed visual, so
[test with the columns of the real visual](#how-to-test-a-change).

---

## Readable measures

### 13. Use variables for steps

```dax
Sales Status =
VAR CurrentSales  = [Sales Amount]
VAR AveragePerDay = DIVIDE ( CurrentSales, COUNTROWS ( VALUES ( Sales[Date] ) ) )
RETURN
    SWITCH (
        TRUE (),
        ISBLANK ( CurrentSales ), BLANK (),
        AveragePerDay >= 1500,    "High",
        AveragePerDay >= 1000,    "Normal",
        "Low"
    )
```

Each step has a name and can be checked by changing `RETURN` temporarily. The main gain is readability: the engine already reuses a simple
measure that appears twice, and in our test a variable made almost no difference in speed. `SWITCH ( TRUE (), … )` is easier to read than
nested `IF`s. The first condition that is true wins, so start with the strictest one.

### 14. Write `Table[Column]` and `[Measure]`

- Always write the table name before a column: `Sales[Amount]`.
- Never write it before a measure: `[Sales Amount]`, not `Sales[Sales Amount]`.

The reader then sees at once whether a name is a column or a measure. This matters, because a measure inside an iterator behaves differently
([rule 11](#11-do-not-call-a-measure-for-every-fact-row)). Format the code with [DAX Formatter](https://www.daxformatter.com/), and start the
temporary columns of a table variable with `@`.

### 15. Format with a format string, not with `FORMAT`

`FORMAT ( [Sales Amount], "#,0" )` returns **text**. Text sorts as text (`9` after `10`), cannot be used on a chart axis, and is never blank, so empty rows
appear. Set the format string of the measure (**Measure tools → Format**) and the value stays a number. For a format that
depends on the value, use a *dynamic format string*.

`FORMAT` is correct where you need text: [titles](../patterns/dynamic-titles.md), tooltips and labels.

---

## How to test a change

A faster measure with another result is not an improvement.

1. **Find the slow visual** with *Performance analyzer* in Power BI Desktop, and copy its query.
2. **Compare the old and the new measure side by side** in the *DAX query view* or in [DAX Studio](https://daxstudio.org/):

   ```dax
   EVALUATE
   FILTER (
       SUMMARIZECOLUMNS (
           'Date'[Date],
           'Product'[Product],
           "Old", [Sales Old],
           "New", [Sales New]
       ),
       NOT ( [Old] == [New] )
   )
   ```

   No rows means no differences. `==` also finds a blank that became a zero. If the measures return decimal numbers, compare
   `ABS ( [Old] - [New] ) > 0.001` instead.
3. **Use the columns of the real visual.** A measure can be fast on a card and slow by day and product.
4. **Clear the cache** before each timing (DAX Studio: *Clear Cache then Run*), and run it several times.

## Sources

- Microsoft: [DAX best practices](https://learn.microsoft.com/dax/best-practices/dax-avoid-avoid-filter-as-filter-argument),
  [converting blanks](https://learn.microsoft.com/dax/best-practices/dax-avoid-converting-blank),
  [error functions](https://learn.microsoft.com/dax/best-practices/dax-error-functions)
- SQLBI: [filter columns, not tables](https://www.sqlbi.com/articles/filter-columns-not-tables-in-dax/)

---

[← All patterns](../README.md#patterns)
