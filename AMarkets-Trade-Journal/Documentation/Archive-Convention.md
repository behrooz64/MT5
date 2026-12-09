# Archive and aggregation convention

## Daily
One file per broker report date: `Reports/YYYY/MM/DD.md`.

## Weekly
One file per ISO week: `Weekly/YYYY/Www.md`. ISO week numbering is used consistently, so week boundaries follow ISO-8601 (Monday start).

## Monthly
One file per calendar month: `Monthly/YYYY-MM.md`.

## Master index
`Data/Daily-Summary.csv` contains one row per report date and is the source for cross-day calculations. Do not store multiple reports for the same account/date as duplicate rows without a report identifier.

## Aggregation rules
- Sum closed trade P/L separately from deposits and withdrawals.
- Net cash-adjusted balance change is not the same as trading P/L.
- Ending balance/equity are point-in-time values; do not sum them across days.
- Deal-level win rate must be labelled as deal-based unless complete trade-cycle reconstruction is performed.
- Week/month summaries must state whether they are complete or partial.
