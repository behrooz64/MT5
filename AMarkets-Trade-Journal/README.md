# AMarkets Trade Journal

This folder contains the structured archive and analysis project for AMarkets Daily Confirmation reports.

## Purpose
- Preserve daily account summaries and trading activity records.
- Separate raw report data from calculated analysis.
- Support daily, weekly, and monthly performance reviews.

## Planned structure
- `Reports/YYYY/MM/`: source daily confirmation reports.
- `Data/Daily-Summary.csv`: one normalized summary row per report.
- `Data/Deals.csv`: deal-level records extracted from source reports.
- `Data/Orders.csv`: order-level records extracted from source reports.
- `Documentation/`: schema, methodology, and project notes.
- `Google-Sheets/`: import-ready templates.

## Data integrity
Only values extracted from the original broker reports should be recorded as raw data. Calculated metrics must be identified as calculations. Missing source rows must never be fabricated.

## Initial report
The first report queued for documentation is the AMarkets Daily Confirmation dated 2026-12-08. Detailed source rows will be added only after extraction and verification.
