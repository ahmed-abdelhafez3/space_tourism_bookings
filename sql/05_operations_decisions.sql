-- 05 | Separate capacity requests and unfinished payments.
SELECT round(avg(lead_days),1) AS advance_days, round(avg(training),1) AS training_hours,
       countif(unresolved) AS open_cases, count(*)-count(lead_days) AS exceptions FROM facts;
SELECT site, countif(unresolved) AS open_cases, countif(status='Waitlisted') AS waiting,
       countif(status='Pending Payment') AS pending FROM facts GROUP BY site ORDER BY open_cases DESC;
SELECT provider, count(*) AS reservations, countif(confirmed) AS confirmations,
       round(100*avg(confirmed::INT),2) AS confirmed_pct,
       countif(status='Waitlisted') AS waiting, countif(status='Pending Payment') AS pending,
       round(100*avg(cancelled::INT),2) AS cancelled_pct,
       round(avg(lead_days),1) AS advance_days, round(avg(training),1) AS training_hours
FROM facts GROUP BY provider ORDER BY confirmations DESC;

-- 06 | Scenario only: hold all other missions fixed and vary Lunar confirmed value.
WITH exposure AS (
 SELECT sum(value_usd) AS total, sum(value_usd) FILTER (destination='Lunar Flyby') AS lunar FROM missions
)
SELECT reduction_pct, round(lunar*reduction_pct/100,2) AS decrease_usd,
       round(total-lunar*reduction_pct/100,2) AS remaining_usd,
       round(lunar*reduction_pct/nullif(total,0),2) AS portfolio_decrease_pct
FROM exposure CROSS JOIN (VALUES (5),(10),(20)) scenarios(reduction_pct) ORDER BY reduction_pct;

-- Compare like-for-like groups before proposing a change to Gold benefits.
SELECT destination, channel, countif(tier='Gold') AS gold_n, countif(tier<>'Gold') AS others_n,
       round(100*avg(confirmed::INT) FILTER (tier='Gold'),2) AS gold_pct,
       round(100*avg(confirmed::INT) FILTER (tier<>'Gold'),2) AS others_pct
FROM facts GROUP BY destination, channel ORDER BY destination, channel;
