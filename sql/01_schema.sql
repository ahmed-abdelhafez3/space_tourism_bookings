-- Workbook grain: one cleaned reservation. Never merge customers by name.
CREATE TABLE bookings (
  id VARCHAR PRIMARY KEY, booked DATE NOT NULL, launch DATE NOT NULL,
  status VARCHAR NOT NULL CHECK(status IN ('Confirmed','Waitlisted','Pending Payment','Cancelled')),
  usd DECIMAL(24,8) NOT NULL CHECK(usd >= 0), provider VARCHAR NOT NULL,
  site VARCHAR NOT NULL, destination VARCHAR NOT NULL, cabin VARCHAR NOT NULL,
  channel VARCHAR NOT NULL, tier VARCHAR NOT NULL, age INTEGER NOT NULL,
  previous INTEGER NOT NULL, insured INTEGER NOT NULL CHECK(insured IN (0,1)),
  training DOUBLE NOT NULL, rating INTEGER CHECK(rating BETWEEN 1 AND 5)
);
INSERT INTO bookings
SELECT nullif(trim(booking_id),''), booking_created_at, launch_date,
       nullif(trim(booking_status),''), ticket_price_usd, nullif(trim(launch_provider),''),
       nullif(trim(launch_site),''), nullif(trim(destination),''), nullif(trim(seat_class),''),
       nullif(trim(booking_channel),''), nullif(trim(loyalty_tier),''),
       age, previous_spaceflights, insurance_purchased, training_hours_completed, post_flight_rating
FROM workbook;

-- Calendar includes zero-volume months. Avoid interpreting absence as growth.
CREATE VIEW calendar_months AS
SELECT month_start::DATE AS period
FROM generate_series(
  (SELECT date_trunc('month',min(booked)) FROM bookings),
  (SELECT date_trunc('month',max(booked)) FROM bookings),
  INTERVAL '1 month') t(month_start);

CREATE VIEW facts AS
SELECT *, date_trunc('month',booked) AS period,
  CASE WHEN launch >= booked THEN launch-booked END AS lead_days,
  CASE WHEN age<18 THEN 'Under 18' WHEN age<30 THEN '18-29'
       WHEN age<45 THEN '30-44' WHEN age<60 THEN '45-59' ELSE '60+' END AS age_band,
  status='Confirmed' AS confirmed, status='Cancelled' AS cancelled,
  status IN ('Waitlisted','Pending Payment') AS unresolved,
  CASE WHEN status='Confirmed' THEN usd ELSE 0 END AS confirmed_usd
FROM bookings;
