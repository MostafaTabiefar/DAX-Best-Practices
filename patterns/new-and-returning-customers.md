---
title: New and Returning Customers in DAX
description: Two DAX patterns that count new and returning customers in Power BI, for the first purchase ever or the first purchase in the selected products.
---

# New and returning customers in DAX

A customer is **new** in the period of the first purchase and **returning** in every later period
with a purchase. Decide one thing first: the first purchase *of anything*, or the first
purchase *of the selected product or store*?

**On this page:**
[Which method?](#which-method-should-i-use) ·
[Method 1](#method-1-first-purchase-of-the-selection) ·
[Method 2](#method-2-first-purchase-ever) ·
[Returning customers](#returning-customers) ·
[Good to know](#good-to-know)

## Which method should I use?

| "New" means | Method | Speed |
|---|---|---|
| New to whatever is selected (product, store, channel) | [1: calculated in the measure](#method-1-first-purchase-of-the-selection) | Slower on large tables |
| New to the company | [2: first purchase date as a column](#method-2-first-purchase-ever) | Fast |

---

## Method 1: First purchase of the selection

```dax
New Customers =
VAR PeriodStart = MIN ( 'Date'[Date] )
VAR CustomersWithFirstDate =
    ADDCOLUMNS (
        VALUES ( Sales[Customer Key] ),    -- customers with a purchase in the period
        "@FirstPurchase", CALCULATE ( MIN ( Sales[Date] ), REMOVEFILTERS ( 'Date' ) )
    )
RETURN
    COUNTROWS ( FILTER ( CustomersWithFirstDate, [@FirstPurchase] >= PeriodStart ) )
```

Only the date filter is removed, so a filter on a category stays active: an old customer who buys from this category for the first
time is new **in this category**.

## Method 2: First purchase ever

The first purchase date never changes with the slicers, so store it in the customer table:

```dax
-- Calculated column in 'Customer' (better: calculate it in the data source)
First Purchase Date =
CALCULATE ( MIN ( Sales[Date] ) )
```

```dax
New Customers (Ever) =
CALCULATE (
    DISTINCTCOUNT ( Sales[Customer Key] ),
    TREATAS ( VALUES ( 'Date'[Date] ), 'Customer'[First Purchase Date] )
)
```

`TREATAS` uses the visible dates as a filter on the first purchase date: "customers with a purchase in this period and
whose first purchase is in this period".

## Returning customers

```dax
Returning Customers =
VAR Customers    = DISTINCTCOUNT ( Sales[Customer Key] )
VAR NewCustomers = [New Customers]    -- or [New Customers (Ever)]
RETURN
    IF ( Customers > 0, Customers - NewCustomers )
```

**Result** for the first months of 2024:

| Month | Customers | New Customers | Returning Customers |
|---|---:|---:|---:|
| 2024-01 | 4 | 4 | 0 |
| 2024-02 | 5 | 1 | 4 |
| 2024-03 | 6 | 1 | 5 |
| 2024-04 | 7 | 1 | 6 |
| 2024-05 | 9 | 2 | 7 |
| 2024-06 | 10 | 1 | 9 |
| **Total** | **10** | **10** | **0** |

For the category *Audio* only, the two definitions are different:

| Month (*Audio*) | Customers | New Customers | New Customers (Ever) |
|---|---:|---:|---:|
| 2024-05 | 6 | *(blank)* | *(blank)* |
| 2024-06 | 6 | **1** | *(blank)* |

In June, one customer who already bought other products buys from *Audio* for the first time.

## Good to know

- **The first months always look too good.** If the data starts in January 2024, everyone who buys in January is "new", also a customer
  since 2015. Load a longer history, or start the chart some months later.
- **Do not add up returning customers.** A customer who returns in three months counts in each month but only once in the total. New
  customers can be added, because everyone is new only once.
- **Leave out cancelled and test orders** in the first purchase date as well. Otherwise a cancelled first order makes the customer
  "returning" at the first real purchase.
- **The period must be continuous.** With *January* and *June* selected, Method 1 uses 1 January as the start, so a
  customer who was new in March and bought again in June is counted as new. Method 2 is correct in this case.

---

[← All patterns](../README.md#patterns)
