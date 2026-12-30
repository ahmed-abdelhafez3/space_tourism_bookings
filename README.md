# Orbit · Space tourism bookings

[Power BI report](dashboard/Orbit.pbix) · [View six pages as PDF](dashboard/Orbit.pdf) · [System analysis & design](dashboard/SYSTEM_DESIGN.md) · [Cleaning notebook](space_tourism_pipeline.ipynb)

**My role · Data cleaning and preparation.** I cleaned the raw booking data using Python and SQL Server. I standardized inconsistent labels and dates, handled 4,517 missing values and removed 180 duplicate rows. The [cleaned Excel workbook](space_tourism_bookings_cleaned.xlsx) contains 10,000 unique booking IDs across 30 columns. The pipeline and before/after checks are documented below.

**Which missions drive booking volume, and which carry the most confirmed value?** Across 10,000 reservations, the two rankings diverge. The dataset includes future launch dates. Treat these figures as a booking scenario, not realized revenue.

![Orbit overview with reservation status, launch trends and mission mix](dashboard/overview.png)

[Overview](dashboard/overview.png) · [Trends](dashboard/trends.png) · [Missions](dashboard/missions.png) · [Passengers](dashboard/passengers.png) · [Operations](dashboard/operations.png) · [Decisions](dashboard/decisions.png)

## From raw records to a decision

1. **Profile the source.** I inspected 10,180 rows and 31 columns in SQL Server. In the [Python notebook](space_tourism_pipeline.ipynb), an age histogram exposed extreme values that compressed most of the distribution into a few bars.
2. **Clean and compare.** I removed internal notes, normalized labels and dates, filled numeric gaps with medians and categorical gaps with modes, and kept structural blanks such as missing flight ratings. I removed 180 duplicates, capped selected outliers using IQR fences and reviewed the distributions again. Capping can change high-ticket totals.
3. **Reconcile.** I wrote the cleaned table back to SQL Server and checked the count. The [SQL checks](sql/booking_checks.sql) include my original queries plus reconciliation by destination. The Excel snapshot has 10,000 rows and 10,000 distinct booking IDs.
4. **Build the report.** I retained 18 fields for the Power BI model and linked the booking calendar and seven business dimensions to Bookings. I separated all reservations from confirmed ticket value so planners can compare demand with financial exposure.

## Mission mix

| Destination | All bookings | Confirmed ticket value (USD) |
| --- | ---: | ---: |
| Lunar Flyby | 1,481 | $152.23B |
| ISS Visit | 1,507 | $71.72B |
| Mars Flyby (Reservation) | 507 | $54.72B |
| Orbital Hotel Stay | 970 | $7.61B |
| Low Earth Orbit | 1,999 | $4.60B |
| Suborbital Hop | 3,536 | $1.68B |

- **Demand planning.** Suborbital Hop accounts for 35.36% of reservations. Use booking volume to plan service capacity.
- **Exposure.** Lunar Flyby accounts for 14.81% of bookings and 52.03% of confirmed value. Stress-test its cancellation exposure separately.
- **Conversion.** 6,506 bookings are confirmed, 1,445 waitlisted, 804 pending payment and 1,245 cancelled. Split follow-up into seat availability and payment resolution.

Open the PBIX in Power BI Desktop. Start with Overview, then use Trends, Missions, Passengers and Operations to investigate the summary on Decisions. Clear filters to reproduce the totals. The embedded snapshot works without a local workbook. Set SourcePath to refresh from Excel. The Decisions page contains static findings that need review after refresh.

## Reproducing the analysis

Use the workbook and PDF to inspect results without a database. To rerun the notebook, load the original CSV (excluded from this public repository) into a local SQL Server database and table named `space_tourism_bookings`. Install ODBC Driver 17 and Python packages pandas, numpy, matplotlib, seaborn, sqlalchemy and pyodbc. Set the DB_SERVER environment variable (default localhost) and use Windows authentication. Run in a dedicated development database because the final cell replaces `space_tourism_cleaned`. Run the cells to display charts inline. Saved outputs are omitted to keep record-level previews out of the notebook.

[Project brief](Project_Description.pdf) · [DAX measures](dashboard/Measures.md)
