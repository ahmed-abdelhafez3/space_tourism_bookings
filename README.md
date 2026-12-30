# Orbit | Space tourism bookings

**Which mission needs the most seats, and which carries the most ticket value?** Suborbital Hop leads demand with 3,536 reservations. Lunar Flyby accounts for just 14.81% of bookings but holds 52.03% of confirmed ticket value. Seat planning and financial exposure point to different priorities.

[Power BI report](dashboard/Orbit.pbix) · [Six-page PDF](dashboard/Orbit.pdf) · [SQL analysis and ERD](sql/README.md) · [30 checks](sql/validation.md) · [DAX measures](dashboard/Measures.md) · [System design](dashboard/SYSTEM_DESIGN.md)

| Reservations | Confirmed ticket value | Confirmation rate | Open cases |
|---:|---:|---:|---:|
| 10,000 | $292.56B | 65.06% | 2,249 |

This dataset describes a booking scenario extending through 2035. Confirmed USD measures the listed value of confirmed tickets. Actual collections, flight completion and future demand require separate evidence.

## Dashboard walkthrough

[Overview](#01-overview) · [Trends](#02-trends) · [Missions](#03-missions) · [Passengers](#04-passengers) · [Operations](#05-operations) · [Decisions](#06-decisions)

Open the PBIX in Power BI Desktop and filter by booking date, destination or provider. Clear filters to reproduce these figures. The embedded snapshot works without a local workbook. Set `SourcePath` to refresh from Excel.

### 01 Overview

The opening page compares reservation status, booking activity and destination mix. Compare the two destination charts to see how ticket prices change the ranking.

**Where bookings stand** — 6,506 reservations are confirmed and 1,245 are cancelled. The remaining 22.49% split into 1,445 waitlisted bookings and 804 awaiting payment. Give the capacity team and payment team separate queues.

![Orbit overview comparing booking status, reservation volume and confirmed USD](dashboard/overview.png)

### 02 Trends

Track bookings by creation date. The monthly timeline and period tables show changes in volume alongside confirmations and cancellations.

**A shift in conversion** — From 2025 to 2026, bookings fell just 1.14%, from 874 to 864. Confirmations fell from 582 to 540 while cancellations rose from 90 to 128. Examine how the destination and provider mix changed before attributing the shift to demand. Coverage starts in July 2021 and ends in October 2035, so both boundary years are partial.

![Annual booking volumes and monthly pace with cumulative comparisons](dashboard/trends.png)

### 03 Missions

Compare cabin mix, median prices and confirmed USD by destination. The value ranking sums confirmed bookings only. Ticket medians cover all statuses.

**The price mix matters** — Suborbital Hop has 35.36% of reservations and about 0.57% of confirmed value. Mars Flyby ranks last in volume but third in confirmed value. The overall mean ticket of $44.27M sits far above the $3.64M median, so use destination-level prices for planning.

![Mission rankings by confirmed value with cabin demand and median prices](dashboard/missions.png)

| Destination | All bookings | Confirmed ticket value (USD) |
| --- | ---: | ---: |
| Lunar Flyby | 1,481 | $152.23B |
| ISS Visit | 1,507 | $71.72B |
| Mars Flyby (Reservation) | 507 | $54.72B |
| Orbital Hotel Stay | 970 | $7.61B |
| Low Earth Orbit | 1,999 | $4.60B |
| Suborbital Hop | 3,536 | $1.68B |

### 04 Passengers

Explore age bands, booking channels, insurance and loyalty tiers at the reservation level. A traveler can potentially hold multiple bookings.

**Check the sample size** — 4,238 reservations report zero previous spaceflights and 62.37% include insurance. Only 1,482 bookings have a rating, all in the confirmed group. The 4.4 average describes those responses. Review coverage by tier before comparing satisfaction.

![Passenger profile with age, insurance, channel and loyalty breakdowns](dashboard/passengers.png)

### 05 Operations

Use the site chart to locate unresolved bookings and the provider table to compare confirmation rates, training and days between booking and launch.

**Where to start** — Cape Canaveral accounts for 771 of 2,249 open cases, about 34.3%. SpaceX leads confirmed volume with 1,905 bookings, while Blue Origin has the highest confirmation rate at 66.65%. One booking was recorded after launch. The 450.8-day average uses the 9,999 valid intervals.

![Open cases by launch site and operational performance by provider](dashboard/operations.png)

### 06 Decisions

The status cards respond to filters. The four written findings summarize the full dataset and need review after a refresh.

**Stress-test the largest exposure** — A 10% reduction in Lunar Flyby confirmed value would reduce the portfolio by $15.22B, or 5.20%, if all other destinations stayed fixed. The [SQL scenario table](sql/05_operations_decisions.sql) also tests 5% and 20% reductions.

**Review the Gold tier** — Gold has 1,229 confirmations from 1,971 bookings (62.35%), below the overall 65.06%. Compare Gold with other tiers within the same channel and destination before changing benefits.

![Decision brief covering concentration, demand, open bookings and loyalty](dashboard/decisions.png)

## Data preparation and verification

**My role · Data cleaning and preparation.** I cleaned the raw booking data using Python and SQL Server. I standardized inconsistent labels and dates, handled 4,517 missing values and removed 180 duplicate rows. The [cleaned Excel workbook](space_tourism_bookings_cleaned.xlsx) contains 10,000 unique booking IDs across 30 columns. The pipeline and before/after checks are documented below.

1. **Profile the source.** I inspected 10,180 rows and 31 columns in SQL Server. In the [Python notebook](space_tourism_pipeline.ipynb), an age histogram exposed extreme values that compressed most of the distribution into a few bars.
2. **Clean and compare.** I removed internal notes, normalized labels and dates, filled numeric gaps with medians and categorical gaps with modes, and kept structural blanks such as missing flight ratings. I removed 180 duplicates, capped selected outliers using IQR fences and reviewed the distributions again. Capping can change high-ticket totals.
3. **Reconcile.** I wrote the cleaned table back to SQL Server and checked the count. The [SQL checks](sql/booking_checks.sql) include my original queries plus reconciliation by destination. The Excel snapshot has 10,000 rows and 10,000 distinct booking IDs.
4. **Build the report.** I retained 18 fields for the Power BI model and linked the booking calendar and seven business dimensions to Bookings. I separated all reservations from confirmed ticket value so planners can compare demand with financial exposure.

5. **Validate independently.** The [DuckDB workflow](sql/README.md) reads the cleaned workbook and checks the results against the embedded Power BI snapshot. [All 30 checks passed](sql/validation.md), including each destination's confirmed USD total.

## Reproducing the analysis

Start with the [SQL instructions](sql/README.md) to reproduce the analysis from the public workbook without a database server.

To rerun the notebook, load the original CSV (excluded from this public repository) into a local SQL Server database and table named `space_tourism_bookings`. Install ODBC Driver 17 and Python packages pandas, numpy, matplotlib, seaborn, sqlalchemy and pyodbc. Set the DB_SERVER environment variable (default localhost) and use Windows authentication. Run in a dedicated development database because the final cell replaces `space_tourism_cleaned`. Run the cells to display charts inline. Saved outputs are omitted to keep record-level previews out of the notebook.

[Project brief](Project_Description.pdf) · [DAX measures](dashboard/Measures.md)

