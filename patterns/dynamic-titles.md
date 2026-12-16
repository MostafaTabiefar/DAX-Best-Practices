---
title: Dynamic Titles in DAX (show the slicer selection)
description: DAX measures for Power BI titles that show the selected filters, the date range and the last data date, with long selections shortened.
---

# Dynamic titles in DAX

A title that says what is selected prevents wrong conclusions, above all when the visual is exported or pasted into an
e-mail. A simple `SELECTEDVALUE` title shows nothing useful when the reader selects two items.

**On this page:**
[Method 1](#method-1-list-of-selected-items) ·
[Method 2](#method-2-date-range) ·
[Method 3](#method-3-last-data-date) ·
[How to use it](#how-to-use-it) ·
[Good to know](#good-to-know)

## Which method should I use?

| The title should show | Method | Example |
|---|---|---|
| The selected categories, stores ... | [1: list of items](#method-1-list-of-selected-items) | `Sales: Accessories, Audio` |
| The selected period | [2: date range](#method-2-date-range) | `2025-07-01 to 2025-08-14` |
| How fresh the data is | [3: last data date](#method-3-last-data-date) | `Data up to 2025-08-14` |

---

## Method 1: List of selected items

```dax
Title with Products =
VAR MaxNames      = 3
VAR SelectedItems = VALUES ( 'Product'[Product] )
VAR ItemCount     = COUNTROWS ( SelectedItems )
VAR ShownItems    = TOPN ( MaxNames, SelectedItems, 'Product'[Product], ASC )
VAR ItemList      = CONCATENATEX ( ShownItems, 'Product'[Product], ", ", 'Product'[Product], ASC )
RETURN
    "Sales: "
        & SWITCH (
            TRUE (),
            NOT ISCROSSFILTERED ( 'Product'[Product] ), "all products",
            ItemCount = 0,                              "no products",
            ItemCount <= MaxNames,                      ItemList,
            ItemList & " and " & ( ItemCount - MaxNames ) & " more"
        )
```

| Selection | Result |
|---|---|
| *(nothing)* | `Sales: all products` |
| Laptop, Cable | `Sales: Cable, Laptop` |
| 5 products | `Sales: Headset, Keyboard, Laptop and 2 more` |
| Category *Audio* | `Sales: Headset, Smart Speaker` |
| Category *Audio* and product *Laptop* | `Sales: no products` |

`ISCROSSFILTERED` is also true when the reader filters another column of the table, such as the category.
`ISFILTERED ( 'Product'[Product] )` would say "all products" in that case.

## Method 2: Date range

```dax
Title with Dates =
VAR LastDateWithSales = CALCULATE ( MAX ( Sales[Date] ), REMOVEFILTERS () )
VAR FirstDay          = MIN ( 'Date'[Date] )
VAR LastDay           = MIN ( MAX ( 'Date'[Date] ), LastDateWithSales )
RETURN
    SWITCH (
        TRUE (),
        FirstDay > LastDateWithSales, "No data for this period yet",
        FirstDay = LastDay,           FORMAT ( FirstDay, "yyyy-mm-dd" ),
        FORMAT ( FirstDay, "yyyy-mm-dd" ) & " to " & FORMAT ( LastDay, "yyyy-mm-dd" )
    )
```

The title ends at the last day with data, not at the end of the selected month.

| Selection (last sale on 2025-08-14) | Result |
|---|---|
| *(nothing)* | `2024-01-01 to 2025-08-14` |
| July and August 2025 | `2025-07-01 to 2025-08-14` |
| 1 July 2025 | `2025-07-01` |
| December 2025 | `No data for this period yet` |

## Method 3: Last data date

```dax
Title with Last Data Date =
"Data up to " & FORMAT ( CALCULATE ( MAX ( Sales[Date] ), REMOVEFILTERS () ), "yyyy-mm-dd" )
```

This is the last date **in the data**, not the time of the last refresh. A refresh can succeed and still load
nothing new; only this date shows it.

---

## How to use it

1. Select the visual, then **Format → General → Title**.
2. Select the **fx** button next to the title text.
3. Set **Format style** to *Field value* and choose the measure.

## Good to know

- **Month names follow the language of the report.** For names that never change, pass a locale:
  `FORMAT ( [Date], "mmm yyyy", "en-US" )`.
- **In `FORMAT`, `mm` is the month and `nn` is the minute.** `mm` directly after `hh` is read as minutes.
- **The title is inside the filter context of its visual.** Filters on the visual itself also change it.

---

[← All patterns](../README.md#patterns)
