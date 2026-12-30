# Orbit | System analysis & design

[Back to the case study](../README.md)

## Decision and scope

Mission planners need a count of reservations by booking date. Finance needs the USD value of confirmed bookings. A single reservation can be pending or cancelled, so the two measures use different status filters. The report does not process payments or predict launches.

## Data flow

```mermaid
flowchart TD
 A[SQL Server raw bookings] --> B[Python profiling and cleaning]
 B --> C[Clean SQL table]
 B --> D[Clean Excel snapshot]
 D --> E[Power BI booking analysis]
 E --> F[Mission volume and trends]
 E --> G[Confirmed USD and status mix]
```

This is a logical flow. The Excel snapshot is the reconciliation reference. A scheduled refresh is outside scope.

## Data contract and interactions

One row per booking_id. The Calendar filters Bookings by booking creation date. Launch date is a separate attribute. Provider, Site, Destination, Cabin, Channel, Status and Tier each filter Bookings in one direction. Never add local currency prices across currencies. Filter the booking period, select a mission and compare its count with its share of confirmed USD. Clear filters before reconciling. Keep passenger and medical fields out of summary views.

## Acceptance checks

| Test | Expected baseline |
| --- | --- |
| Row count vs distinct IDs | 10,000 each |
| Sum of four status counts | 6,506 + 1,445 + 1,245 + 804 = 10,000 |
| Confirmed value | Sum ticket_price_usd where booking_status equals Confirmed = $292,560,791,471.41 |
| Lunar Flyby | 1,481 total reservations and $152.23B confirmed |
| Filter reset | Restore 65.06% confirmation rate |

Counts and amounts were reconciled to the cleaned workbook. After refresh, check for duplicate IDs and new status labels before publishing. Recheck the effect of imputation and capped prices on comparisons of high-value missions.
