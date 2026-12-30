-- 01 | What share has converted, and how much ticket value is confirmed?
SELECT count(*) AS reservations, round(sum(confirmed_usd),2) AS confirmed_value,
       round(100*avg(confirmed::INT),2) AS confirmed_pct,
       round(100*avg(cancelled::INT),2) AS cancelled_pct FROM facts;
SELECT status, count(*) AS bookings, round(100*count(*)/sum(count(*)) OVER (),2) AS share_pct
FROM facts GROUP BY status ORDER BY bookings DESC;

-- 02 | Which calendar years can be compared? Suppress boundary-year growth.
CREATE VIEW annual AS
WITH years AS (
  SELECT year(booked) AS yr, count(*) AS reservations, countif(confirmed) AS confirmations,
         countif(cancelled) AS cancellations FROM facts GROUP BY yr
)
SELECT *, yr>min(yr) OVER () AND yr<max(yr) OVER () AS interior_year FROM years;
SELECT yr, reservations, confirmations, cancellations, interior_year,
       CASE WHEN interior_year AND lag(interior_year) OVER w AND yr=lag(yr) OVER w+1
            THEN round(100*(reservations/nullif(lag(reservations) OVER w,0)-1),2) END AS yoy_pct
FROM annual WINDOW w AS (ORDER BY yr) ORDER BY yr;

-- Calendar join keeps missing months. Cumulative figures are measured at month end.
CREATE VIEW pace AS
WITH monthly AS (
 SELECT c.period, count(f.id) AS bookings
 FROM calendar_months c LEFT JOIN facts f USING(period) GROUP BY c.period
)
SELECT period, bookings,
       round(100*(bookings/nullif(lag(bookings) OVER (ORDER BY period),0)-1),2) AS mom_pct,
       sum(bookings) OVER (PARTITION BY date_trunc('quarter',period) ORDER BY period) AS qtd,
       sum(bookings) OVER (PARTITION BY year(period) ORDER BY period) AS ytd
FROM monthly;
SELECT * FROM pace ORDER BY period;
