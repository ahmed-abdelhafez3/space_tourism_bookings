# Orbit snapshot checks

**30 of 30 passed.** DuckDB reads the cleaned workbook. Expected values come from the report and its embedded Bookings table. USD totals use eight decimal places for individual tickets and half-up rounding to cents after aggregation.

| Metric | SQL | Reference | Result |
|---|---:|---:|---|
| Advance days | 450.80 | 450.80 | Pass |
| Age 30-44 | 4,336.00 | 4,336.00 | Pass |
| Annual 2025 | 874.00 | 874.00 | Pass |
| Cancelled | 1,245.00 | 1,245.00 | Pass |
| Cape open | 771.00 | 771.00 | Pass |
| Confirmed | 6,506.00 | 6,506.00 | Pass |
| Confirmed USD | 292,560,791,471.41 | 292,560,791,471.41 | Pass |
| Date exceptions | 1.00 | 1.00 | Pass |
| Distinct IDs | 10,000.00 | 10,000.00 | Pass |
| First time | 4,238.00 | 4,238.00 | Pass |
| Gold confirmed | 1,229.00 | 1,229.00 | Pass |
| Gold total | 1,971.00 | 1,971.00 | Pass |
| ISS Visit USD | 71,717,377,692.68 | 71,717,377,692.68 | Pass |
| Insured pct | 62.37 | 62.37 | Pass |
| Low Earth Orbit USD | 4,600,095,767.63 | 4,600,095,767.63 | Pass |
| Lunar Flyby USD | 152,228,197,876.82 | 152,228,197,876.82 | Pass |
| Lunar share pct | 52.03 | 52.03 | Pass |
| Mars Flyby (Reservation) USD | 54,724,718,981.67 | 54,724,718,981.67 | Pass |
| Mean rating | 4.40 | 4.40 | Pass |
| Monthly rollup | 10,000.00 | 10,000.00 | Pass |
| Open cases | 2,249.00 | 2,249.00 | Pass |
| Orbital Hotel Stay USD | 7,610,412,760.80 | 7,610,412,760.80 | Pass |
| Pending Payment | 804.00 | 804.00 | Pass |
| Rated | 1,482.00 | 1,482.00 | Pass |
| Reservations | 10,000.00 | 10,000.00 | Pass |
| SpaceX confirmed | 1,905.00 | 1,905.00 | Pass |
| Suborbital Hop USD | 1,679,988,391.81 | 1,679,988,391.81 | Pass |
| Suborbital reservations | 3,536.00 | 3,536.00 | Pass |
| Training hours | 99.70 | 99.70 | Pass |
| Waitlisted | 1,445.00 | 1,445.00 | Pass |
