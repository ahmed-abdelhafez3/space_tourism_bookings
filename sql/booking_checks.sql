use [space_tourism_bookings]

select * from [space_tourism_bookings]
-----------------------------------------------
SELECT COUNT(*) FROM space_tourism_cleaned;

SELECT * FROM space_tourism_cleaned;

-- Reconcile the booking grain and dashboard totals
SELECT COUNT(*) AS raw_rows FROM space_tourism_bookings;
SELECT COUNT(*) AS cleaned_rows, COUNT(DISTINCT booking_id) AS unique_ids
FROM space_tourism_cleaned;

SELECT destination, COUNT(*) AS reservations,
       SUM(CASE WHEN booking_status = 'Confirmed' THEN 1 ELSE 0 END) AS confirmed,
       SUM(CASE WHEN booking_status = 'Confirmed' THEN CAST(ticket_price_usd AS decimal(24,6)) ELSE 0 END) AS confirmed_usd
FROM space_tourism_cleaned
GROUP BY destination
ORDER BY confirmed_usd DESC;
