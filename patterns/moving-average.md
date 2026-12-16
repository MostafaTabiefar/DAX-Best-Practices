---
title: Moving Average in DAX (7-day, 30-day, rolling)
description: Two DAX patterns for a moving average in Power BI. They handle days without sales, the first days of the data and future dates.
---

# Moving average in DAX

A moving average removes the weekly ups and downs so that the trend is visible. There is one
decision to make first: **does a day without sales count as zero, or is it skipped?** The two
answers can be far apart.

**On this page:**
[Which method?](#which-method-should-i-use) ·
[Method 1](#method-1-average-per-calendar-day) ·
[Method 2](#method-2-average-per-active-day) ·
[Good to know](#good-to-know)

## Which method should I use?

| Question | Method | Days without sales |
|---|---|---|
| "How much do we sell per day?" | [1: per calendar day](#method-1-average-per-calendar-day) | Count as zero |
| "How much do we sell on a day when we are open?" | [2: per active day](#method-2-average-per-active-day) | Are skipped |

---

## Method 1: Average per calendar day

```dax
Sales 7-Day Average =
VAR WindowDays         = 7    -- change to 30, 90 ...
VAR FirstDateWithSales = CALCULATE ( MIN ( Sales[Date] ), REMOVEFILTERS () )
VAR LastDateWithSales  = CALCULATE ( MAX ( Sales[Date] ), REMOVEFILTERS () )
VAR WindowEnd          = MIN ( MAX ( 'Date'[Date] ), LastDateWithSales )
VAR WindowStart        = WindowEnd - WindowDays + 1
VAR WindowSales =
    CALCULATE (
        [Sales Amount],
        REMOVEFILTERS ( 'Date' ),
        'Date'[Date] >= WindowStart && 'Date'[Date] <= WindowEnd
    )
RETURN
    IF (
        MIN ( 'Date'[Date] ) <= LastDateWithSales    -- nothing in the future
            && WindowStart >= FirstDateWithSales,    -- only complete windows
        DIVIDE ( WindowSales, WindowDays )
    )
```

## Method 2: Average per active day

```dax
Sales 7-Day Average (Active Days) =
VAR WindowDays         = 7
VAR FirstDateWithSales = CALCULATE ( MIN ( Sales[Date] ), REMOVEFILTERS () )
VAR LastDateWithSales  = CALCULATE ( MAX ( Sales[Date] ), REMOVEFILTERS () )
VAR WindowEnd          = MIN ( MAX ( 'Date'[Date] ), LastDateWithSales )
VAR WindowStart        = WindowEnd - WindowDays + 1
RETURN
    IF (
        MIN ( 'Date'[Date] ) <= LastDateWithSales && WindowStart >= FirstDateWithSales,
        CALCULATE (
            AVERAGEX ( VALUES ( 'Date'[Date] ), [Sales Amount] ),    -- AVERAGEX skips blank days
            REMOVEFILTERS ( 'Date' ),
            'Date'[Date] >= WindowStart && 'Date'[Date] <= WindowEnd
        )
    )
```

**Result** for the first days of the data (there are no sales on Fridays, here 5 January):

| Date | Sales Amount | 7-Day Average | 7-Day Average (Active Days) |
|---|---:|---:|---:|
| 2024-01-01 | 60 | *(blank)* | *(blank)* |
| … | | *(blank)* | *(blank)* |
| 2024-01-05 (Friday) | *(blank)* | *(blank)* | *(blank)* |
| 2024-01-06 | 180 | *(blank)* | *(blank)* |
| 2024-01-07 | 900 | 1,120 (7,840 / 7) | 1,307 (7,840 / 6) |
| 2024-01-08 | 120 | 1,129 | 1,317 |
| 2024-01-09 | 1,220 | 787 | 918 |

The first six days are blank because their windows are not complete. Without that check, the line starts
with an "average" of a single day.

## Good to know

- **Do not use `AVERAGE ( Sales[Amount] )`** for this. It is the average per row of the fact table, not per day.
- **`AVERAGEX` skips blank days, `MEDIANX` does not.** For a moving median, iterate `VALUES ( Sales[Date] )` instead of
  `VALUES ( 'Date'[Date] )`.
- **On a month axis** the measure returns the average of the last 7 days of each month.
- **To end at the previous day** (for example to leave out today), use `LastDateWithSales - 1` in both places.
- **Use a multiple of 7.** A 10-day window contains one or two weekends, depending on the day, so the weekly
  pattern stays in the line.
- **In one visual only?** In Power BI, a visual calculation with `MOVINGAVERAGE` is shorter.
  It [works only in visual calculations](https://learn.microsoft.com/dax/movingaverage-function-dax) and
  counts the rows of the visual, not the days.

---

[← All patterns](../README.md#patterns)
