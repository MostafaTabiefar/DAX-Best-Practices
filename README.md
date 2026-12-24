<div align="center">

# DAX Best Practices for Power BI

**Copy-paste DAX patterns for Power BI, with the edge cases already handled:
blanks, negative values, large numbers and rounding.**

[![Power BI](https://img.shields.io/badge/Power%20BI-DAX-F2C811?logo=powerbi&logoColor=black)](https://learn.microsoft.com/dax/)
[![Works with](https://img.shields.io/badge/works%20with-Analysis%20Services%20%C2%B7%20Fabric-0078D4)](https://learn.microsoft.com/dax/dax-overview)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen)](#contributing)

**English** · [فارسی](README.fa.md)

<img src="assets/social-preview.png" alt="DAX Best Practices: a duration measure turns 90061 seconds into 25:01:01, 360000 into 100:00:00 and keeps blanks blank" width="820">

</div>

---

## Start here

**[15 DAX best practices](guides/dax-best-practices.md)**: a checklist with before and after code. Eight rules for correct
numbers, four for fast visuals (with measured timings) and three for readable measures.

## Patterns

| Pattern | What it solves | Methods |
|---|---|---|
| **Time** | | |
| [**Year over year**](patterns/year-over-year.md) | Compare with last year when the month or year is not finished; YTD; growth % | 3 |
| [**Jalali (Shamsi) time intelligence**](patterns/jalali-time-intelligence.md) | Month to date, year to date, previous month and year in the Persian calendar | 2 |
| [**Moving average**](patterns/moving-average.md) | 7-day or 30-day average, with days without sales and incomplete windows handled | 2 |
| [**Closing stock and last known value**](patterns/last-known-value.md) | Stock, balance and headcount: values that cannot be added over time | 2 |
| **Totals and ranking** | | |
| [**Percent of total**](patterns/percent-of-total.md) | Share of the grand total, the selected total or the parent level; why every row shows 100% | 3 |
| [**Totals that add up**](patterns/totals-that-add-up.md) | When the total row is wrong, when it is right, and how to fix it | 3 |
| [**Ranking, and Top N with "Others"**](patterns/top-n-and-others.md) | Rank with ties and blanks; a Top N chart that keeps the full total | 2 |
| **Customers** | | |
| [**New and returning customers**](patterns/new-and-returning-customers.md) | First purchase ever, or first purchase in the selected category | 2 |
| **Text and labels** | | |
| [**Dynamic titles**](patterns/dynamic-titles.md) | Show the selected items, the date range and the last data date in a title | 3 |
| [**Convert a duration to hh:mm:ss**](patterns/duration-to-time-format.md) | Show seconds or minutes as `hh:mm:ss` or `d:hh:mm:ss`, including durations over 24 hours | 3 |

Have another one in mind? [Suggest it](https://github.com/MostafaTabiefar/DAX-Best-Practices/issues/new).

## Why these patterns?

Many DAX answers online work for the sample value and fail in a real report.
Every pattern in this repository:

- **keeps blanks blank**, so visuals still hide rows without data;
- **handles the edge cases**: incomplete periods, ties, total rows, negative values and rounding;
- **tells you which variant to use** and what its limits are;
- is **tested**: the DAX on the pages runs against a [sample model](tests), and the result tables come from those runs;
- is **formatted and commented** so you can read it in Power BI Desktop.

## Example

Show a duration in seconds as `hh:mm:ss`, with no 24-hour limit
([full pattern and two other methods](patterns/duration-to-time-format.md)):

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

| Input (seconds) | `45` | `90061` | `360000` | `-75` | *(blank)* |
|---|---|---|---|---|---|
| **Result** | `00:00:45` | `25:01:01` | `100:00:00` | `-00:01:15` | *(blank)* |

## How to use a pattern

1. Open a pattern page and pick a method. Each page starts with a *Which method should I use?* table.
2. In Power BI Desktop, select **Home → New measure** and paste the DAX.
3. Replace the placeholder (for example `[Duration in Seconds]`) with your own measure or column.

The patterns use standard DAX, so they also work in Analysis Services tabular
models and Microsoft Fabric semantic models.

## Repository structure

```text
├── guides/         General rules: 15 DAX best practices
├── patterns/       One page per pattern: the problem, the DAX, examples and limits
├── tests/          Synthetic sample model, test queries and expected results
├── assets/         Images
├── README.md       This file (English)
└── README.fa.md    Persian README
```

## Contributing

Corrections, edge cases and new patterns are welcome.

- **Found a bug?** Open an [issue](https://github.com/MostafaTabiefar/DAX-Best-Practices/issues) with the input value, the result you got and the result you expected.
- **Adding a pattern?** Add one Markdown file under [`patterns/`](patterns) in the same layout:
  a short problem statement, a *Which method* table, the DAX, an input → result table and known limits.
  Then add a row to the [Patterns](#patterns) table.
- **Testing a pattern:** add `tests/queries/<page name>.dax` and run the tests. You need SSMS (for its
  ADOMD.NET client) and one of these engines: a new blank file in Power BI Desktop, or Analysis Services 2022 (the free
  Developer edition is enough). For Power BI Desktop use `-Server localhost:<port>`; DAX Studio shows the port in its
  status bar when you connect to the file. The sample model contains only synthetic data and has no data source.

  ```powershell
  .\tests\Test-Patterns.ps1 -Server localhost -Deploy    # the first time: creates the database DaxPatterns
  .\tests\Test-Patterns.ps1 -Server localhost            # compares with tests/expected
  .\tests\Test-Patterns.ps1 -Server localhost -Update    # saves new expected results: check them first
  ```

## Author

**Mostafa Tabiefar**

[![LinkedIn](https://img.shields.io/badge/LinkedIn-Mostafa%20Tabiefar-0A66C2?logo=linkedin&logoColor=white)](https://linkedin.com/in/mostafa-tabiefar)
[![GitHub](https://img.shields.io/badge/GitHub-MostafaTabiefar-181717?logo=github)](https://github.com/MostafaTabiefar)

If these patterns saved you time, please give the repository a ⭐ so other Power BI developers can find it.

## Install the agent skill

```bash
npx skills add MostafaTabiefar/DAX-Best-Practices
```

This adds the skill to Claude Code, Codex, Cursor, Gemini CLI or another agent through the open [skills CLI](https://skills.sh). The skill uses this repository's tools and docs, so also clone the repository (`git clone https://github.com/MostafaTabiefar/DAX-Best-Practices`) and open your agent in that folder.

## License

Released under the [MIT License](LICENSE).

## Use with AI agents

Use the repository skill [$dax-patterns](.agents/skills/dax-patterns/SKILL.md) from this checkout with ChatGPT/Codex tools. For a chat without filesystem access, attach the selected instructions and task files instead.

See [AI usage and an example request](docs/using-with-ai.md) for setup, scope and validation limits.
