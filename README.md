# Orbit · Space tourism bookings

[Power BI report](dashboard/Orbit.pbix) · [View six pages as PDF](dashboard/Orbit.pdf) · [System analysis & design](dashboard/SYSTEM_DESIGN.md) · [Cleaning notebook](space_tourism_pipeline.ipynb)

**My role · Data cleaning and preparation.** I cleaned the raw booking data using Python and SQL Server. I standardized inconsistent labels and dates, handled 4,517 missing values and removed 180 duplicate rows. The [cleaned Excel workbook](space_tourism_bookings_cleaned.xlsx) contains 10,000 unique booking IDs across 30 columns. The pipeline and before/after checks are documented below.

**Which missions drive booking volume, and which carry the most confirmed value?** Across 10,000 reservations, the two rankings diverge. The dataset includes future launch dates. Treat these figures as a booking scenario, not realized revenue.

![Orbit overview with reservation status, launch trends and mission mix](dashboard/overview.png)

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

Open the PBIX in Power BI Desktop. Start with Overview, then use Trends, Missions, Passengers and Operations to investigate the summary on Decisions. Clear filters to reproduce the totals. Refresh may require changing the data source path.

## Data preparation

An end-to-end pipeline that reads raw space tourism booking data from SQL Server,
explores it, cleans it, and writes the cleaned result back as a new table.

## Project Structure

```
├── dashboard/                         # Power BI, PDF, overview and system design
├── space_tourism_pipeline.ipynb         # main pipeline notebook: EDA, cleaning, charts
├── space_tourism_bookings_cleaned.xlsx  # cleaned output, 10,000 rows x 30 columns
├── Project_Description.pdf              # original project brief
└── README.md
```

The raw input (`space_tourism_bookings.csv`, 10,180 rows x 31 columns) is not included in this repository, and neither are the `eda_before/` and `eda_after/` chart folders — the charts are generated when the notebook runs and appear inline in it.

## Setup

1. Install dependencies:
   ```
   pip install pandas numpy matplotlib seaborn sqlalchemy pyodbc python-dotenv
   ```
2. Make sure **ODBC Driver 17 for SQL Server** is installed.
3. Import the raw `space_tourism_bookings.csv` (not in this repo) into a SQL Server
   database (table: `space_tourism_bookings`). The cleaned result of a full run is
   included here as `space_tourism_bookings_cleaned.xlsx`.
4. Create a `.env` file with your own values:
   ```
   DB_SERVER=YOUR_SERVER_NAME
   DB_DATABASE=space_tourism_bookings
   DB_DRIVER=ODBC Driver 17 for SQL Server
   DB_TRUSTED_CONNECTION=yes
   ```
   Windows Authentication is used, so no username/password is required.
   Keep `.env` out of git — never commit real server names or credentials.
5. Run the notebook top to bottom. Charts are saved automatically into
   `eda_before/` and `eda_after/` as PNG files.

## Pipeline Steps

| Step | Description |
|---|---|
| 1. Connect | SQLAlchemy + pyodbc engine, Windows Authentication |
| 2. Load | Read `space_tourism_bookings` (10,180 rows × 31 columns) |
| 3. EDA (before) | Overview, histograms, boxplots, correlation heatmap, category frequency bar charts |
| 4. Clean | Drop `agent_notes` → standardize text casing → standardize dates → fix negative values → fill missing values → remove duplicates → cap outliers (IQR) |
| 5. EDA (after) | Same charts re-run on the cleaned data for comparison |
| 6. Save | Write cleaned data to `space_tourism_cleaned` table |

## Key Cleaning Results

- **Dropped column:** `agent_notes` (internal-only, no analytical value)
- **Standardized casing** in: `launch_provider`, `launch_site`, `booking_status`,
  `payment_method`, `nationality` (e.g. "SPACEX" / "spacex" / "SpaceX" → "SpaceX")
- **Standardized dates:** `launch_date`, `booking_created_at` converted from mixed
  text formats to proper `datetime`
- **Missing values filled:** 4,517 values (median for numeric, mode for categorical).
  `post_flight_rating`, `discount_code_used`, `special_requests`, and `referral_source`
  were intentionally left as-is — their missingness is structural, not a defect
- **Duplicates removed:** 180 exact duplicate rows
- **Outliers capped (IQR method)** in 7 columns: `age`, `ticket_price_usd`,
  `price_local_currency`, `training_hours_completed`, `gforce_tolerance_score`,
  `health_clearance_score`, `luggage_weight_kg`

## Notable Findings

- **`luggage_weight_kg` negative values:** The raw CSV contained 20 negative values
  (data-entry sign errors). During import into SQL Server via SSMS, these were
  converted to `NULL` rather than preserved, so they were handled through
  missing-value imputation instead of sign correction.
- **Currency correlation:** `ticket_price_usd` and `price_local_currency` represent
  the same price in different currencies, but their correlation was only 0.12 in
  the raw data due to extreme outliers distorting the calculation. After cleaning,
  the correlation rose to 0.84, confirming the true underlying relationship.
- **`ticket_price_usd` is the correct column** for any cross-passenger price
  comparison; `price_local_currency` reflects each passenger's own billing currency
  and should not be compared directly across rows.

## Final Output

- **Table:** `space_tourism_cleaned` in SQL Server
- **Shape:** 10,000 rows × 30 columns
- **Missing values remaining:** ~15,183 (all within the 4 structurally-missing columns)
- **Charts:** the notebook writes them to `eda_before/` (raw data) and `eda_after/`
  (cleaned data) as PNG files when it runs — histograms, boxplots, correlation
  heatmap, and category frequency bar charts for direct before/after comparison.
  They are not stored in this repository; the outputs are inline in the notebook

## Business Questions & Findings

**Which `seat_class` has the highest cancellation rate?**
`VIP Command Deck` has the highest cancellation rate at 14.0%, followed by
`Window Pod` (12.6%) and `Economy Orbit` (12.6%). `Zero-G Deluxe` has the lowest
at 11.9%. The spread across classes is fairly narrow, but the premium tier
shows a slightly higher tendency to cancel — worth flagging to the sales team.

**Which `referral_source` yields the highest-value bookings?**
Customers referred via `Instagram` book the highest-value tickets on average
($46.08M), followed by `Online Ad` ($45.40M). `Space Expo Event` referrals
have the lowest average ($40.99M). The gap is modest but consistent, suggesting
Instagram may be a channel worth prioritizing for high-value acquisition.

**Does `previous_spaceflights` correlate with `post_flight_rating`?**
No meaningful correlation was found (r = -0.014). Average ratings stay close
to 4.4/5 regardless of how many previous spaceflights a passenger has had,
suggesting service quality is perceived consistently across experience levels.
