---
title: Ranking and Top N with Others in DAX
description: DAX patterns for ranking in Power BI (RANKX with ties and blanks) and for a Top N chart with an "Others" row that keeps the total correct.
---

# Ranking, and Top N with "Others", in DAX

A Top N filter on a visual hides the other rows, and the total then shows only the top rows. This page
gives a rank measure that behaves well, and a Top N chart with an **Others** row, so the
total stays the real total.

**On this page:**
[Which method?](#which-method-should-i-use) ·
[Method 1](#method-1-rank) ·
[Method 2](#method-2-top-n-and-others) ·
[Good to know](#good-to-know)

## Which method should I use?

| You want | Use |
|---|---|
| Only the top rows, and the total of those rows | The **Top N** filter in the filter pane. No DAX needed |
| A rank number in a table | [Method 1](#method-1-rank) |
| The top rows, one "Others" row and the full total | [Method 2](#method-2-top-n-and-others) |

---

## Method 1: Rank

```dax
Product Rank =
IF (
    ISINSCOPE ( 'Product'[Product] ) && NOT ISBLANK ( [Sales Amount] ),
    RANKX ( ALLSELECTED ( 'Product' ), [Sales Amount] )
)
```

| Product | Sales Amount | Product Rank |
|---|---:|---:|
| Laptop | 487,200 | 1 |
| Monitor | 60,000 | 2 |
| Headset | 36,270 | 3 |
| Webcam | 36,270 | 3 |
| Smart Speaker | 28,800 | 5 |
| Docking Station | *(blank)* | *(blank)* |
| **Total** | 681,090 | *(blank)* |

- **No rank in the total row** (`ISINSCOPE`) and none for products without sales. Without the second check, a product with no
  sales gets a rank and appears in the visual.
- **Ties share a rank** and the next number is skipped: 3, 3, 5. For 3, 3, 4 add the last argument:
  `RANKX ( ALLSELECTED ( 'Product' ), [Sales Amount], , DESC, DENSE )`.
- **Rank inside each category:** use `ALLSELECTED ( 'Product'[Product] )` instead of `ALLSELECTED ( 'Product' )`
  and put the category on the rows.

> [!WARNING]
> `RANKX ( 'Product', [Sales Amount] )` returns 1 in every row. Inside a row, `'Product'` contains only the current
> product. The table must be `ALL` or `ALLSELECTED`.

## Method 2: Top N and Others

"Others" is not a product, so it needs a table of labels. Create it once. Do **not** relate it to other tables:

```dax
-- Calculated table
Product Label =
UNION (
    SELECTCOLUMNS ( 'Product', "Product", 'Product'[Product], "Sort Order", 1 ),
    ROW ( "Product", "Others", "Sort Order", 2 )
)
```

Put `'Product Label'[Product]` on the axis, and use this measure:

```dax
Sales Top N and Others =
VAR RowsToShow   = 3    -- or a what-if parameter
VAR CurrentLabel = SELECTEDVALUE ( 'Product Label'[Product] )
VAR AllProducts  = ALLSELECTED ( 'Product'[Product] )
VAR TopProducts =
    TOPN (
        RowsToShow,
        AllProducts,
        [Sales Amount], DESC,
        'Product'[Product], ASC    -- breaks ties, so there are never more than RowsToShow rows
    )
RETURN
    SWITCH (
        TRUE (),
        NOT ISINSCOPE ( 'Product Label'[Product] ),
            [Sales Amount],
        CurrentLabel = "Others",
            CALCULATE ( [Sales Amount], EXCEPT ( AllProducts, TopProducts ) ),
        CurrentLabel IN TopProducts,
            CALCULATE ( [Sales Amount], 'Product'[Product] = CurrentLabel )
    )
```

| Label | Sales Top N and Others |
|---|---:|
| Laptop | 487,200 |
| Monitor | 60,000 |
| Headset | 36,270 |
| Others | 97,620 |
| **Total** | **681,090** |

Headset and Webcam have the same sales. The second sort expression in `TOPN` picks one of them, by name.

The other products return BLANK, so the visual hides them. The top products are calculated again for every slicer selection.

To keep *Others* at the bottom, add `'Product Label'[Sort Order]` to the visual (for example in the tooltips) and sort by it, or sort
by a measure that returns `-1` for *Others*.

## Good to know

- **`TOPN` returns more rows than N when there is a tie** at the last position. That is why Method 2 has a second sort
  expression.
- **`TOPN` does not sort the result.** It only selects rows. Sort in the visual, or with the third and fourth arguments of `CONCATENATEX`.
- **Two products with the same name** are merged, because the measures rank `'Product'[Product]`. Make the names unique
  first, for example by adding the product code.
- **Do not name a variable `TopCount`.** It is a reserved word and gives a syntax error.

---

[← All patterns](../README.md#patterns)
