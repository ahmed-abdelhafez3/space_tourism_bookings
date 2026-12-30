-- Profile the input and preserve missing ratings. A date exception still counts as a booking.
SELECT count(*) AS rows_read, count(DISTINCT booking_id) AS distinct_ids,
       count(*)-count(DISTINCT booking_id) AS extra_rows,
       countif(post_flight_rating IS NULL) AS unrated,
       countif(age<>floor(age) OR previous_spaceflights<>floor(previous_spaceflights)
          OR insurance_purchased<>floor(insurance_purchased)
          OR post_flight_rating<>floor(post_flight_rating)) AS fractional_codes
FROM workbook;
SELECT min(booked) AS first_booking, max(booked) AS last_booking,
       countif(launch<booked) AS invalid_intervals, count(lead_days) AS valid_intervals,
       min(lead_days) AS min_days, max(lead_days) AS max_days FROM facts;
SELECT status, count(*) AS bookings, count(rating) AS rated,
       countif(training<0 OR previous<0 OR age<0) AS negative_inputs
FROM facts GROUP BY status ORDER BY bookings DESC;
