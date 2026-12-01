---
title: Convert a Duration to hh:mm:ss in DAX (Power BI)
description: Three DAX patterns that show a duration in seconds or minutes as hh:mm:ss or d:hh:mm:ss in Power BI. They handle blanks, negative values and durations longer than 24 hours.
---

# Convert a duration to hh:mm:ss in DAX

Durations are usually stored as plain numbers: call length in seconds, ticket
resolution time in minutes. Report readers want to see `02:35:10`, not `9310`.
This page gives three DAX patterns for Power BI, Analysis Services and Microsoft
Fabric, and tells you which one to use.

**On this page:**
[Which method?](#which-method-should-i-use) ·
[Method 1](#method-1-under-24-hours-keep-the-measure-numeric) ·
[Method 2](#method-2-seconds-to-hhmmss-any-length) ·
[Method 3](#method-3-minutes-to-dhhmmss) ·
[Other input units](#other-input-units) ·
[Good to know](#good-to-know) ·
[Why not TIME()?](#why-not-time0-0-seconds)

## Which method should I use?

| Your durations | Method | Example output | Measure returns |
|---|---|---|---|
| Always under 24 hours | [1: format string](#method-1-under-24-hours-keep-the-measure-numeric) | `02:35:10` | A number (date/time) |
| Any length, shown as total hours | [2: seconds to hh:mm:ss](#method-2-seconds-to-hhmmss-any-length) | `125:00:00` | Text |
| Any length, with days shown separately | [3: minutes to d:hh:mm:ss](#method-3-minutes-to-dhhmmss) | `5:05:00:00` | Text |

All three methods **return BLANK for blank input**, so visuals still hide rows
without data. They work in measures and in calculated columns.

Methods 2 and 3 also:

- handle **any length** (100 hours stays `100:00:00`) and **negative durations** (`-00:01:15`);
- **round to the nearest second once**, then use whole-number arithmetic only, so there are no floating-point rounding errors.

---

## Method 1: Under 24 hours, keep the measure numeric

**Input:** duration in seconds · **Output:** `hh:mm:ss` · **Limit:** under 24 hours

This method does not convert the value to text. The measure returns a number
and only its *format string* shows it as a time. Because the value stays a number,
it sorts correctly by duration.

```dax
Duration as Time =
VAR TotalSeconds = [Duration in Seconds]    -- replace with your measure
RETURN
    IF (
        NOT ISBLANK ( TotalSeconds ),
        CONVERT ( TotalSeconds / 86400, DATETIME )    -- 86,400 seconds in a day
    )
```

Then set the measure's format string to **`hh:mm:ss`**: select the measure,
then in **Measure tools → Format** (or the **Properties** pane in Model view) enter
`hh:mm:ss` as a custom format.

> [!WARNING]
> A date/time value restarts at midnight, so **25 hours shows as `01:00:00`**.
> If a duration can reach 24 hours, use [Method 2](#method-2-seconds-to-hhmmss-any-length)
> or [Method 3](#method-3-minutes-to-dhhmmss). Method 1 does not support negative durations.

**Need the result as text** (for a dynamic title or a tooltip string)? Use the same
conversion inside `FORMAT`. It has the same 24-hour limit:

```dax
Duration as Time (Text) =
VAR TotalSeconds = [Duration in Seconds]
RETURN
    IF (
        NOT ISBLANK ( TotalSeconds ),
        FORMAT ( CONVERT ( TotalSeconds / 86400, DATETIME ), "hh:mm:ss" )
    )
```

---

## Method 2: Seconds to hh:mm:ss (any length)

**Input:** duration in seconds · **Output:** `hh:mm:ss`, with as many hour digits as needed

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

| `[Duration in Seconds]` | Result |
|---:|---|
| *(blank)* | *(blank)* |
| `45` | `00:00:45` |
| `3599` | `00:59:59` |
| `90061` | `25:01:01` |
| `360000` | `100:00:00` |
| `-75` | `-00:01:15` |
| `59.6` | `00:01:00` |

**How it works:** the value is rounded to whole seconds once, at the start. After
that, `QUOTIENT` and `MOD` work on whole numbers only, so there is no
floating-point rounding error. `FORMAT ( n, "00" )` pads to at least two digits
but keeps longer numbers, so `100` hours stays `100`. (`RIGHT ( "0" & n, 2 )`
would cut it to `00`.)

---

## Method 3: Minutes to d:hh:mm:ss

**Input:** duration in minutes · **Output:** `d:hh:mm:ss`

```dax
Duration as Text (Days) =
VAR InputMinutes = [Duration in Minutes]    -- replace with your measure
VAR TotalSeconds = ROUND ( InputMinutes * 60, 0 )
VAR AbsSeconds   = ABS ( TotalSeconds )
VAR DaysPart     = QUOTIENT ( AbsSeconds, 86400 )
VAR HoursPart    = QUOTIENT ( MOD ( AbsSeconds, 86400 ), 3600 )
VAR MinutesPart  = QUOTIENT ( MOD ( AbsSeconds, 3600 ), 60 )
VAR SecondsPart  = MOD ( AbsSeconds, 60 )
RETURN
    IF (
        NOT ISBLANK ( InputMinutes ),
        IF ( TotalSeconds < 0, "-" )
            & FORMAT ( DaysPart, "0" ) & ":"
            & FORMAT ( HoursPart, "00" ) & ":"
            & FORMAT ( MinutesPart, "00" ) & ":"
            & FORMAT ( SecondsPart, "00" )
    )
```

| `[Duration in Minutes]` | Result |
|---:|---|
| *(blank)* | *(blank)* |
| `13` | `0:00:13:00` |
| `90.5` | `0:01:30:30` |
| `1439` | `0:23:59:00` |
| `1500` | `1:01:00:00` |
| `14400.25` | `10:00:00:15` |
| `-90` | `-0:01:30:00` |

> [!TIP]
> For a friendlier label such as `1d 01:00:00`, change the separator after the days:
> `& FORMAT ( DaysPart, "0" ) & "d "`.

---

## Other input units

Methods 1 and 2 take seconds and Method 3 takes minutes. For another unit,
convert it in the first variable (decimals are fine):

| Your duration is in | Input for Methods 1 and 2 (seconds) | Input for Method 3 (minutes) |
|---|---|---|
| Milliseconds | `[Duration] / 1000` | `[Duration] / 60000` |
| Seconds | `[Duration]` | `[Duration] / 60` |
| Minutes | `[Duration] * 60` | `[Duration]` |
| Hours | `[Duration] * 3600` | `[Duration] * 60` |

If you store a start and an end time instead of a duration, compute the seconds
with `DATEDIFF`:

```dax
Duration in Seconds =
SUMX ( Calls, DATEDIFF ( Calls[Start], Calls[End], SECOND ) )
```

## Good to know

- **Text sorts as text.** In a table visual, `100:00:00` sorts before `25:00:00`.
  To sort by duration, use Method 1, or sort by the numeric measure instead.
- **Charts need numbers.** A text measure cannot go on a chart's value axis.
  Plot the numeric duration and use the text measure in tables, cards and tooltips.
- **Totals and averages:** these patterns only format the number they receive.
  For an average duration, give them an average measure, e.g.
  `AVERAGE ( Calls[Duration Seconds] )`.

## Why not TIME(0, 0, seconds)?

`FORMAT ( TIME ( 0, 0, [Seconds] ), "HH:mm:ss" )` is a common answer online,
but it has three problems in real reports:

1. **It fails above 32,767 seconds** (about 9 hours): each `TIME` argument
   [must be between 0 and 32,767](https://learn.microsoft.com/dax/time-function-dax).
2. **It wraps at 24 hours:** 25 hours shows as `01:00:00`.
3. **Blank input still returns text** (`00:00:00`). `FORMAT` never returns BLANK,
   so every row in the visual shows a value, even rows without data.

> [!NOTE]
> **Copied an earlier version of this page?** Please update it. The earlier
> Method 1 used `TIME()` (see above). The earlier Method 2 cut hours to two digits
> (100 hours showed as `00:00:00`). The earlier Method 3 used fractions of a day,
> which made many results one second short (13 minutes showed as `0:00:12:59`).
> All three returned text for blank input.

---

[← All patterns](../README.md#patterns)
