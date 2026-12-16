---
title: Percent of Total in DAX (grand total, visual total, parent)
description: Three DAX patterns for percent of total in Power BI, and why a sort-by column can make every row show 100%.
---

# Percent of total in DAX

"What share of sales is this product?" has three different answers, because
"total" can mean three things: everything, what the reader selected in the
slicers, or the group above the current row. Choose the total first, then the pattern.

**On this page:**
[Which method?](#which-method-should-i-use) ·
[Method 1](#method-1-share-of-the-grand-total) ·
[Method 2](#method-2-share-of-the-selected-total) ·
[Method 3](#method-3-share-of-the-parent-level) ·
[Every row shows 100%?](#every-row-shows-100) ·
[Good to know](#good-to-know)

## Which method should I use?

| The total is | Method | When the reader selects two categories |
|---|---|---|
| All products, whatever is selected | [1: grand total](#method-1-share-of-the-grand-total) | The visible rows add up to less than 100% |
| Only what the reader selected | [2: selected total](#method-2-share-of-the-selected-total) | The visible rows add up to 100% |
| The level above in a hierarchy | [3: parent level](#method-3-share-of-the-parent-level) | Products add up to 100% inside each category |

If you are not sure, use Method 2. It matches what readers see on the page.

The examples use `[Sales Amount] = SUM ( Sales[Amount] )` and a `'Product'` table with
`[Product]` and `[Category]` columns. Set the format string of each measure to `0.0%`.

---

## Method 1: Share of the grand total

```dax
% of All Products =
DIVIDE (
    [Sales Amount],
    CALCULATE ( [Sales Amount], REMOVEFILTERS ( 'Product' ) )
)
```

Only the product filters are removed. Filters on dates, customers or stores still apply,
so for 2025 the share is a share of 2025 sales.

## Method 2: Share of the selected total

```dax
% of Selected Products =
DIVIDE (
    [Sales Amount],
    CALCULATE ( [Sales Amount], ALLSELECTED ( 'Product' ) )
)
```

`ALLSELECTED` removes the filter that comes from the rows of the visual and keeps the
filters from slicers and the filter pane.

**Result** with a slicer on the categories *Accessories* and *Audio*, all dates:

| Product | Sales Amount | % of All Products | % of Selected Products |
|---|---:|---:|---:|
| Headset | 36,270 | 5.3% | 27.1% |
| Webcam | 36,270 | 5.3% | 27.1% |
| Smart Speaker | 28,800 | 4.2% | 21.5% |
| Keyboard | 24,300 | 3.6% | 18.1% |
| DVD Drive | 4,200 | 0.6% | 3.1% |
| Cable | 4,050 | 0.6% | 3.0% |
| **Total** | **133,890** | **19.7%** | **100.0%** |

## Method 3: Share of the parent level

Use this one in a matrix with **Category → Product** on the rows.

```dax
% of Parent =
VAR CurrentAmount = [Sales Amount]
VAR ParentAmount =
    SWITCH (
        TRUE (),
        -- test the lowest level first
        ISINSCOPE ( 'Product'[Product] ),  CALCULATE ( [Sales Amount], ALLSELECTED ( 'Product'[Product] ) ),
        ISINSCOPE ( 'Product'[Category] ), CALCULATE ( [Sales Amount], ALLSELECTED ( 'Product'[Category] ) ),
        CurrentAmount    -- grand total row: 100%
    )
RETURN
    DIVIDE ( CurrentAmount, ParentAmount )
```

| Category | Product | Sales Amount | % of Parent |
|---|---|---:|---:|
| **Audio** | | **65,070** | **9.6%** of all products |
| | Headset | 36,270 | 55.7% of Audio |
| | Smart Speaker | 28,800 | 44.3% of Audio |
| **Computers** | | **547,200** | **80.3%** of all products |
| | Laptop | 487,200 | 89.0% of Computers |
| | Monitor | 60,000 | 11.0% of Computers |

---

## Every row shows 100%?

This is the most common surprise with percent of total. It happens when:

- the measure removes the filter from **one column**, such as `REMOVEFILTERS ( 'Date'[Month] )`;
- and that column has a **Sort by column** setting, such as `Month` sorted by `Month Number`.

The visual also groups by the sort column. The filter on `Month Number` is still there, so
the "total" is the current month again.

```dax
% of Year (Wrong) =
DIVIDE (
    [Sales Amount],
    CALCULATE ( [Sales Amount], REMOVEFILTERS ( 'Date'[Month] ) )
)
```

Remove the filter from both columns:

```dax
% of Year =
DIVIDE (
    [Sales Amount],
    CALCULATE ( [Sales Amount], REMOVEFILTERS ( 'Date'[Month], 'Date'[Month Number] ) )
)
```

| Month (2024) | Sales Amount | % of Year (Wrong) | % of Year |
|---|---:|---:|---:|
| Jan | 28,720 | 100.0% | 8.5% |
| Feb | 28,460 | 100.0% | 8.4% |
| Mar | 28,420 | 100.0% | 8.4% |

## Good to know

- **Use `DIVIDE`, not `/`.** If the total is zero or blank, `DIVIDE` returns BLANK instead of
  `Infinity` or `NaN`.
- **Do not remove filters from the whole fact table.** `REMOVEFILTERS ( Sales )` also removes the
  filters on dates, customers and every other table related to `Sales`, so the share is calculated
  over all years.
- **Shares of a distinct count do not add up to 100%.** A customer who buys two products is
  counted in both rows but only once in the total.

---

[← All patterns](../README.md#patterns)
