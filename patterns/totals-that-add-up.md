---
title: Fix Wrong Totals in DAX (Power BI matrix and table)
description: Why the total row in Power BI is not the sum of the rows, when that is correct, and the DAX pattern that fixes it when it is not.
---

# Totals that add up in DAX

The total row of a Power BI table is **not** the sum of the rows above it. Power BI calculates the measure again, without the
filter of the row. For `SUM` the result is the same. For a measure with `IF`, `MAX`, `MIN` or a
multiplication, it is not.

**On this page:**
[Is the total wrong?](#is-the-total-really-wrong) ·
[Method 1](#method-1-sum-the-rows) ·
[Method 2](#method-2-two-columns-on-the-rows) ·
[Method 3](#method-3-a-different-calculation-in-the-total) ·
[Good to know](#good-to-know)

## Is the total really wrong?

Check this first. Often the total is correct and must not be "fixed":

| Measure | The total is | Do |
|---|---|---|
| Ratio, percentage, average price | Correct: the ratio of the totals | Nothing |
| Distinct count (customers, orders) | Correct: each customer counts once | Nothing |
| Capped, floored or conditional amount (bonus, overtime, shortage) | Wrong: the rule was applied to the total | [Method 1](#method-1-sum-the-rows) or [2](#method-2-two-columns-on-the-rows) |
| Quantity × price | Wrong if you multiply two aggregates | `SUMX ( Sales, Sales[Quantity] * RELATED ( 'Product'[Price] ) )` |

---

## Method 1: Sum the rows

Example: a bonus is paid on the part of the sales above 25,000, **per product**.

```dax
Sales Above Target (Wrong Total) =
MAX ( [Sales Amount] - 25000, 0 )
```

```dax
Sales Above Target =
SUMX (
    VALUES ( 'Product'[Product] ),    -- the level at which the rule applies
    VAR ProductSales = [Sales Amount]
    RETURN
        IF ( NOT ISBLANK ( ProductSales ), MAX ( ProductSales - 25000, 0 ) )
)
```

**Result** for 2025:

| Product | Sales Amount | Sales Above Target (Wrong Total) | Sales Above Target |
|---|---:|---:|---:|
| Laptop | 235,200 | 210,200 | 210,200 |
| Smart Speaker | 28,800 | 3,800 | 3,800 |
| Monitor | 28,500 | 3,500 | 3,500 |
| Headset | 17,640 | 0 | 0 |
| **Total** (all products) | 341,430 | **316,430** | **217,500** |

In a product row, `VALUES` contains one product and the result does not change. In the total row it contains all
products, so the rule is applied to each product and then added.

The `IF` keeps products without sales blank. `MAX ( BLANK () - 25000, 0 )` is `0`, not blank, so without the `IF` every
product that was never sold appears in the visual with a zero.

## Method 2: Two columns on the rows

If the rule applies per product **and** month, iterate over the combinations that exist in the data:

```dax
Sales Above Monthly Target =
SUMX (
    SUMMARIZE ( Sales, 'Product'[Product], 'Date'[Year Month] ),
    MAX ( [Sales Amount] - 2000, 0 )
)
```

`SUMMARIZE` over the fact table returns only combinations with sales. This is much smaller than
`CROSSJOIN` of all products and all months.

## Method 3: A different calculation in the total

Sometimes the total should show something else, such as the average of the rows:

```dax
Sales (Average in Total) =
IF (
    ISINSCOPE ( 'Product'[Product] ),
    [Sales Amount],
    AVERAGEX ( VALUES ( 'Product'[Product] ), [Sales Amount] )
)
```

Say so in the title of the visual. Readers expect a sum.

---

## Good to know

- **Put the business level in the measure, not the level of the visual.** If the bonus is per product, the measure
  must iterate products, also when the visual shows categories.
- **Use `ISINSCOPE`, not `HASONEVALUE`, to detect a total row.** When a slicer leaves one product, `HASONEVALUE` is also true
  in the total row.
- **Iterate a column with few values.** `SUMX ( VALUES ( Sales[Order Number] ), [Measure] )` evaluates the measure once
  per order and can be very slow.

---

[← All patterns](../README.md#patterns)
