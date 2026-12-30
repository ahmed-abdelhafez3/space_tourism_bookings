# Orbit SQL analysis

[Dashboard walkthrough](../README.md) · [Snapshot checks](validation.md) · [Power BI measures](../dashboard/Measures.md)

## Run the six-page analysis

Download and extract the [repository ZIP](https://github.com/ahmed-abdelhafez3/space_tourism_bookings/archive/refs/heads/main.zip). Open Windows Command Prompt at the repository root. The following commands use Python 3.12.

```bat
py -3.12 -m venv .venv
.venv\Scripts\python -m pip install -r sql\requirements.txt
.venv\Scripts\python sql\run.py
```

[The runner](run.py) reads 16 analytical columns from the cleaned Excel workbook. It excludes passenger names, medical fields and free text from the SQL layer. DuckDB runs the numbered scripts in memory and prints aggregate tables. A successful run ends with **PASS**. To test another copy, pass its path after the script name. The checks use the published snapshot and will flag changes.

## SQL walkthrough

| Script | Questions and techniques |
|---|---|
| [01 · Schema](01_schema.sql) | Enforce a booking primary key, trim labels, type dates and money, derive status flags and build a monthly calendar. |
| [02 · Quality](02_quality.sql) | Count missing ratings, duplicate IDs, fractional codes and invalid dates. Constraints stop the load on duplicate keys or invalid statuses. |
| [03 · Overview and trends](03_overview_trends.sql) | Calculate status shares and confirmed USD. Use a calendar join, LAG and cumulative windows for MoM, YoY, QTD and YTD. |
| [04 · Missions and passengers](04_missions_passengers.sql) | Compare dense ranks for volume and value, median and mean prices, insurance, channel mix and rating coverage. |
| [05 · Operations and decisions](05_operations_decisions.sql) | Split open cases by site, compare providers, test Lunar exposure and compare Gold with other tiers within destination and channel. |
| [06 · Validation](06_validate.sql) | Check 30 fixed expectations against SQL results and raise an error on a mismatch. |

## Logical ERD

The Power BI model uses these dimensions. DuckDB keeps their labels on each booking and joins an independent monthly calendar for trend analysis.

```mermaid
erDiagram
    CALENDAR ||--o{ BOOKINGS : booked
    DESTINATION ||--o{ BOOKINGS : targets
    PROVIDER ||--o{ BOOKINGS : operates
    SITE ||--o{ BOOKINGS : hosts
    CABIN ||--o{ BOOKINGS : seats
    CHANNEL ||--o{ BOOKINGS : sells
    STATUS ||--o{ BOOKINGS : classifies
    TIER ||--o{ BOOKINGS : groups
    BOOKINGS {
        string id PK
        date booked
        date launch
        decimal usd
        int rating
    }
```

## Measurement choices

- Count each reservation once. A booking ID cannot identify a unique traveler across trips.
- Use the booking creation date for trends. The first and last years have partial coverage. The annual SQL suppresses growth when either year is a boundary year. Monthly figures include partial months.
- Only confirmed reservations contribute to confirmed USD. Median and mean ticket prices cover every status. The original cleaning pipeline capped selected outliers, which can affect high-ticket comparisons.
- Sum before rounding. The Low Earth Orbit sum of 4,600,095,767.625 USD rounds half-up to **4,600,095,767.63**. Rounding ties to even would give a one-cent difference.
- Preserve all reservations for counts. Exclude the single negative lead time from interval averages and retain missing ratings as NULL.
- The Lunar sensitivity table changes confirmed USD alone. It assumes no substitution, price response or change to other destinations.

## Original SQL Server workflow

[booking_checks.sql](booking_checks.sql) is the original SQL Server script for the raw and cleaned tables used by the [notebook](../space_tourism_pipeline.ipynb). It requires the private raw source and can display individual records. Run it locally in the original development database. The numbered DuckDB workflow starts from the public cleaned workbook and leaves SQL Server untouched.
