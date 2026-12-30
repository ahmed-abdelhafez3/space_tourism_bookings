-- Fixed PBIX snapshot baseline. Review changes before updating expected values.
CREATE VIEW checks AS
SELECT metric, actual, expected, actual IS NOT DISTINCT FROM expected AS passed
FROM (VALUES
 ('Reservations', (SELECT count(*) FROM facts), 10000),
 ('Distinct IDs', (SELECT count(DISTINCT id) FROM facts), 10000),
 ('Confirmed', (SELECT count(*) FROM facts WHERE status='Confirmed'), 6506),
 ('Waitlisted', (SELECT count(*) FROM facts WHERE status='Waitlisted'), 1445),
 ('Cancelled', (SELECT count(*) FROM facts WHERE status='Cancelled'), 1245),
 ('Pending Payment', (SELECT count(*) FROM facts WHERE status='Pending Payment'), 804),
 ('Confirmed USD', (SELECT round(sum(confirmed_usd),2) FROM facts), 292560791471.41),
 ('Annual 2025', (SELECT reservations FROM annual WHERE yr=2025), 874),
 ('Monthly rollup', (SELECT sum(bookings) FROM pace), 10000),
 ('ISS Visit USD', (SELECT round(value_usd,2) FROM missions WHERE destination='ISS Visit'), 71717377692.68),
 ('Low Earth Orbit USD', (SELECT round(value_usd,2) FROM missions WHERE destination='Low Earth Orbit'), 4600095767.63),
 ('Lunar Flyby USD', (SELECT round(value_usd,2) FROM missions WHERE destination='Lunar Flyby'), 152228197876.82),
 ('Mars Flyby (Reservation) USD', (SELECT round(value_usd,2) FROM missions WHERE destination='Mars Flyby (Reservation)'), 54724718981.67),
 ('Orbital Hotel Stay USD', (SELECT round(value_usd,2) FROM missions WHERE destination='Orbital Hotel Stay'), 7610412760.8),
 ('Suborbital Hop USD', (SELECT round(value_usd,2) FROM missions WHERE destination='Suborbital Hop'), 1679988391.81),
 ('Suborbital reservations', (SELECT bookings FROM missions WHERE destination='Suborbital Hop'), 3536),
 ('Lunar share pct', (SELECT round(value_pct,2) FROM missions WHERE destination='Lunar Flyby'), 52.03),
 ('First time', (SELECT countif(previous=0) FROM facts), 4238),
 ('Insured pct', (SELECT round(100*avg(insured),2) FROM facts), 62.37),
 ('Rated', (SELECT count(rating) FROM facts), 1482),
 ('Mean rating', (SELECT round(avg(rating),1) FROM facts), 4.4),
 ('Age 30-44', (SELECT countif(age_band='30-44') FROM facts), 4336),
 ('Gold confirmed', (SELECT confirmations FROM loyalty WHERE tier='Gold'), 1229),
 ('Gold total', (SELECT reservations FROM loyalty WHERE tier='Gold'), 1971),
 ('Advance days', (SELECT round(avg(lead_days),1) FROM facts), 450.8),
 ('Date exceptions', (SELECT countif(lead_days IS NULL) FROM facts), 1),
 ('Training hours', (SELECT round(avg(training),1) FROM facts), 99.7),
 ('Open cases', (SELECT countif(unresolved) FROM facts), 2249),
 ('Cape open', (SELECT countif(unresolved AND site='Cape Canaveral') FROM facts), 771),
 ('SpaceX confirmed', (SELECT countif(confirmed AND provider='SpaceX') FROM facts), 1905)
) v(metric, actual, expected);
SELECT * FROM checks ORDER BY metric;
SELECT CASE WHEN bool_and(passed) THEN 'PASS' ELSE error('Snapshot mismatch') END AS validation FROM checks;
