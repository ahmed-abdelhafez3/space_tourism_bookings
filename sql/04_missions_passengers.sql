-- 03 | Compare volume and confirmed exposure on different denominators.
CREATE VIEW missions AS
WITH portfolio AS (
 SELECT destination, count(*) AS bookings, countif(confirmed) AS confirmations,
        sum(confirmed_usd) AS value_usd, median(usd) AS median_ticket, avg(usd) AS mean_ticket
 FROM facts GROUP BY destination
)
SELECT *, dense_rank() OVER (ORDER BY bookings DESC) AS volume_rank,
       dense_rank() OVER (ORDER BY value_usd DESC) AS value_rank,
       100*bookings/sum(bookings) OVER () AS volume_pct,
       100*value_usd/nullif(sum(value_usd) OVER (),0) AS value_pct
FROM portfolio;
SELECT destination, bookings, volume_rank, value_rank, round(volume_pct,2) AS volume_share,
       round(value_pct,2) AS value_share, round(100*confirmations/bookings,2) AS confirmed_pct,
       round(value_usd,2) AS confirmed_value, round(median_ticket,2) AS median_ticket,
       round(mean_ticket,2) AS mean_ticket FROM missions ORDER BY value_rank;
SELECT cabin, count(*) AS reservations FROM facts GROUP BY cabin ORDER BY reservations DESC;
SELECT median(usd) AS median_usd, avg(usd) AS mean_usd FROM facts;

-- 04 | How much coverage do passenger metrics have?
SELECT countif(previous=0) AS first_timers, round(100*avg(insured),2) AS insured_pct,
       count(rating) AS rated, round(avg(rating),1) AS mean_rating,
       round(100*count(rating)/count(*),2) AS rated_pct FROM facts;
SELECT age_band, count(*) AS reservations FROM facts GROUP BY age_band ORDER BY reservations DESC;
SELECT channel, count(*) AS reservations FROM facts GROUP BY channel ORDER BY reservations DESC;
CREATE VIEW loyalty AS
SELECT tier, count(*) AS reservations, countif(confirmed) AS confirmations,
       round(100*avg(confirmed::INT),2) AS confirmed_pct,
       round(100*avg(cancelled::INT),2) AS cancelled_pct,
       round(100*avg(insured),2) AS insured_pct, count(rating) AS rated
FROM facts GROUP BY tier;
SELECT * FROM loyalty ORDER BY confirmed_pct;
