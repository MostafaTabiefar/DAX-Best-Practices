---
title: Closing Stock and Last Known Value in DAX (semi-additive measures)
description: DAX patterns for stock, balance and headcount in Power BI. Show the value at the end of the period, or the last known value of each item, instead of a sum over days.
---

# Closing stock and last known value in DAX

Stock levels, account balances and headcounts cannot be added over time: 20 units on Monday and
20 units on Tuesday are not 40 units. They can be added over products or stores. The total of a month must be
the value **at the end** of the month.

**On this page:**
[Which method?](#which-method-should-i-use) ·
[Method 1](#method-1-value-on-the-last-snapshot) ·
[Method 2](#method-2-last-known-value-of-each-item) ·
[Good to know](#good-to-know)

## Which method should I use?

| Your data | Method | An item that is missing from the last snapshot |
|---|---|---|
| Every snapshot contains all items (missing = none left) | [1: last snapshot](#method-1-value-on-the-last-snapshot) | Is blank |
| Items are counted on different days, or only when they change | [2: last known value](#method-2-last-known-value-of-each-item) | Keeps its last value |

The examples use an `Inventory` table with one row per product and count date: `[Date]`, `[Product Key]`, `[Units]`.

---

## Method 1: Value on the last snapshot

```dax
Closing Stock =
VAR LastSnapshot =
    CALCULATE ( MAX ( Inventory[Date] ), REMOVEFILTERS ( 'Product' ) )    -- one date for all products
RETURN
    CALCULATE ( SUM ( Inventory[Units] ), 'Date'[Date] = LastSnapshot )
```

`REMOVEFILTERS ( 'Product' )` matters. Without it, each product uses its own last date, and the rows no longer add
up to the total.

## Method 2: Last known value of each item

```dax
Last Known Stock =
VAR LastVisibleDate  = MAX ( 'Date'[Date] )
VAR LastSnapshotEver = CALCULATE ( MAX ( Inventory[Date] ), REMOVEFILTERS () )
RETURN
    IF (
        MIN ( 'Date'[Date] ) <= LastSnapshotEver,    -- do not repeat the value in the future
        SUMX (
            VALUES ( 'Product'[Product Key] ),
            VAR LastCount =
                CALCULATE (
                    MAX ( Inventory[Date] ),
                    REMOVEFILTERS ( 'Date' ),
                    'Date'[Date] <= LastVisibleDate
                )
            RETURN
                CALCULATE (
                    SUM ( Inventory[Units] ),
                    REMOVEFILTERS ( 'Date' ),
                    'Date'[Date] = LastCount
                )
        )
    )
```

**Result** for August 2025. Stock is counted every Saturday; the Keyboard was last counted in July:

| Product | Sum over days (wrong) | With `LASTDATE` | Closing Stock | Last Known Stock |
|---|---:|---:|---:|---:|
| Headset | 52 | *(blank)* | 23 | 23 |
| Keyboard | *(blank)* | *(blank)* | *(blank)* | 23 |
| Laptop | 48 | *(blank)* | 21 | 21 |
| Monitor | 58 | *(blank)* | 26 | 26 |
| **Total** | 158 | *(blank)* | **70** | **93** |

---

## Good to know

- **`LASTDATE ( 'Date'[Date] )` is often blank.** It returns the last day of the *calendar* month, 31 August.
  If nothing was counted on that day, the result is blank. Both methods use the last date *in the data*.
- **Opening stock** is the last known stock before the period starts. In Method 2, add
  `VAR FirstVisibleDate = MIN ( 'Date'[Date] )` and replace `<= LastVisibleDate` with `< FirstVisibleDate`.
- **Method 2 calculates per item**, so it is slower. With many thousands of items, add the missing
  rows in the data source and use Method 1.
- **An item that no longer exists keeps its last value in Method 2.** Write a final row with `0` when an item is closed.
- **Average stock** over a period is `AVERAGEX ( VALUES ( Inventory[Date] ), CALCULATE ( SUM ( Inventory[Units] ) ) )`.

---

[← All patterns](../README.md#patterns)
