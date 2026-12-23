---
name: dax-patterns
description: "Adapt the DAX patterns in this repository for totals, ranking, customer cohorts, duration formatting and Jalali or Gregorian time comparisons. Use when choosing or correcting a measure with these patterns."
---

# DAX Patterns

## Choose the pattern before writing DAX

Read [the pattern index](../../../README.md#patterns) and the matching page's method-selection table. Use [the checklist](../../../guides/dax-best-practices.md) for a measure review. Do not load all pattern pages for a single measure.

- Totals or shares: `patterns/totals-that-add-up.md`, `patterns/percent-of-total.md`.
- Ranking: `patterns/top-n-and-others.md`; retain tie handling and the total when folding Others.
- Comparisons: `patterns/year-over-year.md`, `patterns/jalali-time-intelligence.md`, `patterns/moving-average.md`.
- Snapshot balances: `patterns/last-known-value.md`; do not sum stock across dates.
- Customer definitions: `patterns/new-and-returning-customers.md`; distinguish first ever purchase from first in the selected category.
- Labels or duration: `patterns/dynamic-titles.md`, `patterns/duration-to-time-format.md`.

Establish the base measure, table grain, active relationships, calendar, filter scope and expected total. Adapt the selected method to actual identifiers. Preserve BLANK versus zero and numeric versus formatted-text output. For incomplete periods, state the comparison cutoff. A display string is not a numeric measure for axes or aggregation.

Return the measure, why this method fits, any intentional change to totals, and checks for an empty selection, a leaf row and the total. Use the matching query and expected CSV in `tests/queries/` and `tests/expected/` as examples. For maintained pattern changes, inspect `tests/Test-Patterns.ps1` and run it only against an authorized disposable model; `-Deploy` creates the sample model. Without a DAX engine, mark numeric validation pending.

## Repository context

This skill uses the tools and documentation in this repository checkout. Resolve the checkout before running commands and run them from its root. If this skill was copied elsewhere, locate the checkout first; copying this folder alone does not copy the application or its tools. Follow [AGENTS.md](../../../AGENTS.md).

For a chat without repository access, use the attached files, request only the missing source needed for the task, deliver complete proposed files/commands and mark unrun checks pending. Do not claim local execution or live changes from a written example.
