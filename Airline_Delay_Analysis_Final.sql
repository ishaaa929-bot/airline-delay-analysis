-- =====================================================
-- PROJECT: AIRLINE DELAY ANALYSIS
-- DATASET: US Domestic Flights - 2019
-- DATABASE: airline_delay_analysis
-- TABLE: flights_2019_raw
-- TOTAL RECORDS: 7,422,037
-- =====================================================


-- SECTION 1: DATABASE SELECTION

USE airline_delay_analysis;


-- SECTION 2: DATA VALIDATION


-- 2.1 Total number of records

SELECT COUNT(*) AS total_records
FROM flights_2019_raw;


-- 2.2 Date range

SELECT
    MIN(FL_DATE) AS first_flight_date,
    MAX(FL_DATE) AS last_flight_date
FROM flights_2019_raw;


-- =====================================================
-- SECTION 3: DATA QUALITY CHECKS
-- =====================================================


-- 3.1 Missing values in important columns

SELECT
    COUNT(*) AS total_records,
    SUM(FL_DATE IS NULL) AS missing_dates,
    SUM(OP_UNIQUE_CARRIER IS NULL) AS missing_carriers,
    SUM(ORIGIN IS NULL) AS missing_origins,
    SUM(DEST IS NULL) AS missing_destinations,
    SUM(DEP_DELAY IS NULL) AS missing_dep_delays,
    SUM(ARR_DELAY IS NULL) AS missing_arr_delays
FROM flights_2019_raw;


-- 3.2 Duplicate flight combinations

SELECT
    FL_DATE,
    OP_UNIQUE_CARRIER,
    OP_CARRIER_FL_NUM,
    ORIGIN,
    DEST,
    DEP_TIME,
    COUNT(*) AS duplicate_count
FROM flights_2019_raw
GROUP BY
    FL_DATE,
    OP_UNIQUE_CARRIER,
    OP_CARRIER_FL_NUM,
    ORIGIN,
    DEST,
    DEP_TIME
HAVING COUNT(*) > 1;


-- 3.3 Numerical range checks

SELECT
    MIN(DEP_DELAY) AS min_dep_delay,
    MAX(DEP_DELAY) AS max_dep_delay,
    MIN(ARR_DELAY) AS min_arr_delay,
    MAX(ARR_DELAY) AS max_arr_delay,
    MIN(DISTANCE) AS min_distance,
    MAX(DISTANCE) AS max_distance,
    MIN(AIR_TIME) AS min_air_time,
    MAX(AIR_TIME) AS max_air_time
FROM flights_2019_raw;

-- =====================================================
-- SECTION 4: EXPLORATORY DATA ANALYSIS
-- =====================================================

-- 4.1 Overall flight delay performance

SELECT
    COUNT(*) AS total_flights,
    SUM(ARR_DELAY IS NOT NULL) AS flights_with_arrival_data,
    SUM(ARR_DELAY >= 15) AS delayed_flights,
    ROUND(
        100.0 * SUM(ARR_DELAY >= 15) /
        SUM(ARR_DELAY IS NOT NULL), 2
    ) AS delayed_flight_percentage,
    ROUND(AVG(ARR_DELAY), 2) AS average_arrival_delay,
    ROUND(AVG(DEP_DELAY), 2) AS average_departure_delay
FROM flights_2019_raw;

-- 4.2 Monthly flight delay trends

SELECT
    MONTH(FL_DATE) AS month_number,
    MONTHNAME(FL_DATE) AS month_name,
    COUNT(*) AS total_flights,
    SUM(ARR_DELAY >= 15) AS delayed_flights,
    ROUND(
        100.0 * SUM(ARR_DELAY >= 15) /
        SUM(ARR_DELAY IS NOT NULL), 2
    ) AS delayed_flight_percentage,
    ROUND(AVG(ARR_DELAY), 2) AS average_arrival_delay
FROM flights_2019_raw
GROUP BY
    MONTH(FL_DATE),
    MONTHNAME(FL_DATE)
ORDER BY month_number;

-- 4.3 Airline-wise delay performance

SELECT
    OP_UNIQUE_CARRIER AS airline,
    COUNT(*) AS total_flights,
    SUM(ARR_DELAY >= 15) AS delayed_flights,
    ROUND(
        100.0 * SUM(ARR_DELAY >= 15) /
        SUM(ARR_DELAY IS NOT NULL), 2
    ) AS delayed_flight_percentage,
    ROUND(AVG(ARR_DELAY), 2) AS average_arrival_delay
FROM flights_2019_raw
GROUP BY OP_UNIQUE_CARRIER
HAVING SUM(ARR_DELAY IS NOT NULL) > 0
ORDER BY delayed_flight_percentage DESC;


-- 4.4 Day-of-week delay performance

SELECT 
   dayofweek(FL_DATE) AS day_number,
   dayname(FL_DATE) AS day_name,
   count(*) total_flights,
   sum(arr_delay>=15) AS delay_flights,
   ROUND(
   100.0*sum(ARR_DELAY>=15)/sum(ARR_DELAY IS NOT NULL),2 
   ) AS delayed_flight_percentage,
   ROUND(AVG(ARR_DELAY),2) AS avg_arrival_delay
FROM flights_2019_raw
GROUP BY DAYOFWEEK(FL_DATE),DAYNAME(FL_DATE)
ORDER BY day_number;

-- 4.5 Airport wise departure delay performance

SELECT
  Origin AS airport,
  count(*) AS total_flights,
  ROUND(
  100.0 * SUM(DEP_DELAY>15)/SUM(DEP_DELAY IS NOT NULL),2) AS delayed_flight_percentage,
  ROUND(avg(DEP_DELAY), 2) AS average_departure_delay
FROM flights_2019_raw
GROUP BY ORIGIN
HAVING SUM(DEP_DELAY IS NOT NULL) > 0
ORDER BY delayed_flight_percentage DESC;

-- 4.6 Airport-wise delay performance (minimum 5,000 flights)

SELECT
    ORIGIN AS airport,
    COUNT(*) AS total_flights,
    SUM(DEP_DELAY >= 15) AS delayed_flights,
    ROUND(
        100.0 * SUM(DEP_DELAY >= 15) /
        SUM(DEP_DELAY IS NOT NULL), 2
    ) AS delayed_flight_percentage,
    ROUND(AVG(DEP_DELAY), 2) AS average_departure_delay
FROM flights_2019_raw
GROUP BY ORIGIN
HAVING COUNT(*) >= 5000
    AND SUM(DEP_DELAY IS NOT NULL) > 0
ORDER BY delayed_flight_percentage DESC;

  -- 4.7 Airline-wise departure delay performance

SELECT
    OP_UNIQUE_CARRIER AS airline,
    COUNT(*) AS total_flights,
    SUM(DEP_DELAY >= 15) AS delayed_flights,
    ROUND(
        100.0 * SUM(DEP_DELAY >= 15) /
        SUM(DEP_DELAY IS NOT NULL), 2
    ) AS delayed_flight_percentage,
    ROUND(AVG(DEP_DELAY), 2) AS average_departure_delay
FROM flights_2019_raw
GROUP BY OP_UNIQUE_CARRIER
HAVING SUM(DEP_DELAY IS NOT NULL) > 0
ORDER BY delayed_flight_percentage DESC;

-- 4.8 Departure vs arrival delay recovery

SELECT 
count(*) AS late_departure_flights,
SUM(ARR_DELAY<=0) AS arrived_on_time_or_early,
ROUND(
100*SUM(ARR_DELAY<=0)/COUNT(*),2
)AS recovery_percentage,
ROUND(
AVG(DEP_DELAY-ARR_DELAY),2
)average_delay_reduction
from flights_2019_raw
WHERE DEP_DELAY>0
AND ARR_DELAY IS NOT NULL;

-- 4.9 Departure delay carryover analysis

SELECT
 ROUND(AVG(DEP_DELAY),2) AS avg_dep_delay,
 ROUND(AVG(ARR_DELAY),2) AS avg_arr_delay,
 ROUND(
 AVG(ARR_DELAY)/AVG(DEP_DELAY) *100,2 
 ) AS delay_carryover_percentage
 
 FROM flights_2019_raw
 WHERE DEP_DELAY > 0
 AND ARR_DELAY IS NOT NULL;
 
 -- 4.10 Departure delay severity analysis

SELECT
    CASE
        WHEN DEP_DELAY <= 0 THEN 'On time/Early'
        WHEN DEP_DELAY < 15 THEN 'Minor (1-14 min)'
        WHEN DEP_DELAY < 60 THEN 'Moderate (15-59 min)'
        WHEN DEP_DELAY < 120 THEN 'Severe (60-119 min)'
        ELSE 'Extreme (120+ min)'
    END AS delay_category,

    COUNT(*) AS total_flights,

    ROUND(
        100.0 * COUNT(*) /
        (SELECT COUNT(*)
         FROM flights_2019_raw
         WHERE DEP_DELAY IS NOT NULL), 2
    ) AS percentage

FROM flights_2019_raw
WHERE DEP_DELAY IS NOT NULL
GROUP BY delay_category
ORDER BY MIN(DEP_DELAY);

-- 4.11 Arrival delay severity analysis

SELECT
    CASE
        WHEN ARR_DELAY <= 0 THEN 'On time/Early'
        WHEN ARR_DELAY < 15 THEN 'Minor (1-14 min)'
        WHEN ARR_DELAY < 60 THEN 'Moderate (15-59 min)'
        WHEN ARR_DELAY < 120 THEN 'Severe (60-119 min)'
        ELSE 'Extreme (120+ min)'
    END AS delay_category,

    COUNT(*) AS total_flights,

    ROUND(
        100.0 * COUNT(*) /
        (SELECT COUNT(*)
         FROM flights_2019_raw
         WHERE ARR_DELAY IS NOT NULL), 2
    ) AS percentage

FROM flights_2019_raw
WHERE ARR_DELAY IS NOT NULL
GROUP BY delay_category
ORDER BY MIN(ARR_DELAY);


-- 4.12 Overall delay causes

-- 4.12 Overall delay causes

SELECT
    'Carrier' AS delay_cause,
    COUNT(CASE WHEN CARRIER_DELAY > 0 THEN 1 END) AS flights_with_cause,
    SUM(COALESCE(CARRIER_DELAY, 0)) AS total_delay_minutes
FROM flights_2019_raw

UNION ALL

SELECT
    'Weather',
    COUNT(CASE WHEN WEATHER_DELAY > 0 THEN 1 END),
    SUM(COALESCE(WEATHER_DELAY, 0))
FROM flights_2019_raw

UNION ALL

SELECT
    'NAS',
    COUNT(CASE WHEN NAS_DELAY > 0 THEN 1 END),
    SUM(COALESCE(NAS_DELAY, 0))
FROM flights_2019_raw

UNION ALL

SELECT
    'Security',
    COUNT(CASE WHEN SECURITY_DELAY > 0 THEN 1 END),
    SUM(COALESCE(SECURITY_DELAY, 0))
FROM flights_2019_raw

UNION ALL

SELECT
    'Late Aircraft',
    COUNT(CASE WHEN LATE_AIRCRAFT_DELAY > 0 THEN 1 END),
    SUM(COALESCE(LATE_AIRCRAFT_DELAY, 0))
FROM flights_2019_raw;


-- 4.13 Delay cause contribution percentage

WITH cause_totals AS (

    SELECT 'Carrier' AS delay_cause,
           SUM(COALESCE(CARRIER_DELAY, 0)) AS total_delay_minutes
    FROM flights_2019_raw

    UNION ALL

    SELECT 'Weather',
           SUM(COALESCE(WEATHER_DELAY, 0))
    FROM flights_2019_raw

    UNION ALL

    SELECT 'NAS',
           SUM(COALESCE(NAS_DELAY, 0))
    FROM flights_2019_raw

    UNION ALL

    SELECT 'Security',
           SUM(COALESCE(SECURITY_DELAY, 0))
    FROM flights_2019_raw

    UNION ALL

    SELECT 'Late Aircraft',
           SUM(COALESCE(LATE_AIRCRAFT_DELAY, 0))
    FROM flights_2019_raw
)

SELECT
    delay_cause,
    total_delay_minutes,
    ROUND(
        total_delay_minutes * 100.0 /
        SUM(total_delay_minutes) OVER (),
        2
    ) AS contribution_percentage
FROM cause_totals
ORDER BY contribution_percentage DESC;



-- 4.14 Delay causes by airline

SELECT
    OP_UNIQUE_CARRIER AS airline,

    SUM(COALESCE(CARRIER_DELAY, 0)) AS carrier_delay_minutes,

    SUM(COALESCE(WEATHER_DELAY, 0)) AS weather_delay_minutes,

    SUM(COALESCE(NAS_DELAY, 0)) AS nas_delay_minutes,

    SUM(COALESCE(SECURITY_DELAY, 0)) AS security_delay_minutes,

    SUM(COALESCE(LATE_AIRCRAFT_DELAY, 0)) AS late_aircraft_delay_minutes,

    SUM(
        COALESCE(CARRIER_DELAY, 0) +
        COALESCE(WEATHER_DELAY, 0) +
        COALESCE(NAS_DELAY, 0) +
        COALESCE(SECURITY_DELAY, 0) +
        COALESCE(LATE_AIRCRAFT_DELAY, 0)
    ) AS total_delay_minutes

FROM flights_2019_raw

GROUP BY OP_UNIQUE_CARRIER

ORDER BY total_delay_minutes DESC;



-- 4.15 Delay cause distribution within each airline

WITH airline_totals AS (
    SELECT
        OP_UNIQUE_CARRIER AS airline,

        SUM(COALESCE(CARRIER_DELAY, 0)) AS carrier_delay,
        SUM(COALESCE(WEATHER_DELAY, 0)) AS weather_delay,
        SUM(COALESCE(NAS_DELAY, 0)) AS nas_delay,
        SUM(COALESCE(SECURITY_DELAY, 0)) AS security_delay,
        SUM(COALESCE(LATE_AIRCRAFT_DELAY, 0)) AS late_aircraft_delay

    FROM flights_2019_raw
    GROUP BY OP_UNIQUE_CARRIER
),

cause_distribution AS (
    SELECT airline, 'Carrier' AS delay_cause,
           carrier_delay AS delay_minutes,
           carrier_delay + weather_delay + nas_delay +
           security_delay + late_aircraft_delay AS total_minutes
    FROM airline_totals

    UNION ALL

    SELECT airline, 'Weather', weather_delay,
           carrier_delay + weather_delay + nas_delay +
           security_delay + late_aircraft_delay
    FROM airline_totals

    UNION ALL

    SELECT airline, 'NAS', nas_delay,
           carrier_delay + weather_delay + nas_delay +
           security_delay + late_aircraft_delay
    FROM airline_totals

    UNION ALL

    SELECT airline, 'Security', security_delay,
           carrier_delay + weather_delay + nas_delay +
           security_delay + late_aircraft_delay
    FROM airline_totals

    UNION ALL

    SELECT airline, 'Late Aircraft', late_aircraft_delay,
           carrier_delay + weather_delay + nas_delay +
           security_delay + late_aircraft_delay
    FROM airline_totals
)

SELECT
    airline,
    delay_cause,
    delay_minutes,
    ROUND(delay_minutes * 100.0 / NULLIF(total_minutes, 0), 2)
        AS contribution_percentage
FROM cause_distribution
ORDER BY airline, contribution_percentage DESC;



-- 4.16 Monthly delay cause analysis

SELECT
    MONTH(FL_DATE) AS month_number,
    MONTHNAME(FL_DATE) AS month_name,

    SUM(COALESCE(CARRIER_DELAY, 0)) AS carrier_delay_minutes,

    SUM(COALESCE(WEATHER_DELAY, 0)) AS weather_delay_minutes,

    SUM(COALESCE(NAS_DELAY, 0)) AS nas_delay_minutes,

    SUM(COALESCE(SECURITY_DELAY, 0)) AS security_delay_minutes,

    SUM(COALESCE(LATE_AIRCRAFT_DELAY, 0)) AS late_aircraft_delay_minutes,

    SUM(
        COALESCE(CARRIER_DELAY, 0) +
        COALESCE(WEATHER_DELAY, 0) +
        COALESCE(NAS_DELAY, 0) +
        COALESCE(SECURITY_DELAY, 0) +
        COALESCE(LATE_AIRCRAFT_DELAY, 0)
    ) AS total_delay_minutes

FROM flights_2019_raw

GROUP BY MONTH(FL_DATE), MONTHNAME(FL_DATE)

ORDER BY month_number;




-- 4.17 Monthly delay cause contribution percentage

WITH monthly_causes AS (
    SELECT
        MONTH(FL_DATE) AS month_number,
        MONTHNAME(FL_DATE) AS month_name,

        SUM(COALESCE(CARRIER_DELAY, 0)) AS carrier_delay,
        SUM(COALESCE(WEATHER_DELAY, 0)) AS weather_delay,
        SUM(COALESCE(NAS_DELAY, 0)) AS nas_delay,
        SUM(COALESCE(SECURITY_DELAY, 0)) AS security_delay,
        SUM(COALESCE(LATE_AIRCRAFT_DELAY, 0)) AS late_aircraft_delay

    FROM flights_2019_raw
    GROUP BY MONTH(FL_DATE), MONTHNAME(FL_DATE)
)

SELECT
    month_number,
    month_name,

    ROUND(carrier_delay * 100.0 /
        NULLIF(carrier_delay + weather_delay + nas_delay +
        security_delay + late_aircraft_delay, 0), 2)
        AS carrier_percentage,

    ROUND(weather_delay * 100.0 /
        NULLIF(carrier_delay + weather_delay + nas_delay +
        security_delay + late_aircraft_delay, 0), 2)
        AS weather_percentage,

    ROUND(nas_delay * 100.0 /
        NULLIF(carrier_delay + weather_delay + nas_delay +
        security_delay + late_aircraft_delay, 0), 2)
        AS nas_percentage,

    ROUND(security_delay * 100.0 /
        NULLIF(carrier_delay + weather_delay + nas_delay +
        security_delay + late_aircraft_delay, 0), 2)
        AS security_percentage,

    ROUND(late_aircraft_delay * 100.0 /
        NULLIF(carrier_delay + weather_delay + nas_delay +
        security_delay + late_aircraft_delay, 0), 2)
        AS late_aircraft_percentage

FROM monthly_causes
ORDER BY month_number;



-- 4.18 Monthly flight delay intensity

SELECT
    MONTH(FL_DATE) AS month_number,
    MONTHNAME(FL_DATE) AS month_name,

    COUNT(*) AS total_flights,

    SUM(ARR_DELAY >= 15) AS delayed_flights,

    ROUND(
        100.0 * SUM(ARR_DELAY >= 15) /
        COUNT(ARR_DELAY), 2
    ) AS delayed_flight_percentage,

    ROUND(AVG(ARR_DELAY), 2) AS average_arrival_delay

FROM flights_2019_raw

GROUP BY MONTH(FL_DATE), MONTHNAME(FL_DATE)

ORDER BY month_number;


-- 4.19 Day-of-week delay patterns across months

SELECT
    MONTH(FL_DATE) AS month_number,
    MONTHNAME(FL_DATE) AS month_name,

    DAYOFWEEK(FL_DATE) AS weekday_number,
    DAYNAME(FL_DATE) AS weekday,

    COUNT(ARR_DELAY) AS total_flights,

    SUM(ARR_DELAY >= 15) AS delayed_flights,

    ROUND(
        100.0 * SUM(ARR_DELAY >= 15) /
        COUNT(ARR_DELAY), 2
    ) AS delayed_flight_percentage,

    ROUND(AVG(ARR_DELAY), 2) AS average_arrival_delay

FROM flights_2019_raw

GROUP BY
    MONTH(FL_DATE),
    MONTHNAME(FL_DATE),
    DAYOFWEEK(FL_DATE),
    DAYNAME(FL_DATE)

ORDER BY
    month_number,
    weekday_number;



-- 4.20 Destination airport arrival delay performance

SELECT
    DEST AS destination_airport,

    COUNT(*) AS total_flights,

    SUM(ARR_DELAY >= 15) AS delayed_flights,

    ROUND(
        100.0 * SUM(ARR_DELAY >= 15) /
        COUNT(ARR_DELAY), 2
    ) AS delayed_flight_percentage,

    ROUND(AVG(ARR_DELAY), 2) AS average_arrival_delay

FROM flights_2019_raw

GROUP BY DEST

HAVING COUNT(*) >= 5000
    AND COUNT(ARR_DELAY) > 0

ORDER BY delayed_flight_percentage DESC;



-- 4.21 Airport departure vs arrival delay performance

SELECT
    airport,
    total_departures,
    total_arrivals,
    avg_departure_delay,
    avg_arrival_delay,
    departure_delay_percentage,
    arrival_delay_percentage

FROM (
    SELECT
        ORIGIN AS airport,
        COUNT(DEP_DELAY) AS total_departures,
        ROUND(AVG(DEP_DELAY), 2) AS avg_departure_delay,
        ROUND(
            100.0 * SUM(DEP_DELAY >= 15) /
            COUNT(DEP_DELAY), 2
        ) AS departure_delay_percentage
    FROM flights_2019_raw
    GROUP BY ORIGIN
) AS departures

JOIN (
    SELECT
        DEST AS airport,
        COUNT(ARR_DELAY) AS total_arrivals,
        ROUND(AVG(ARR_DELAY), 2) AS avg_arrival_delay,
        ROUND(
            100.0 * SUM(ARR_DELAY >= 15) /
            COUNT(ARR_DELAY), 2
        ) AS arrival_delay_percentage
    FROM flights_2019_raw
    GROUP BY DEST
) AS arrivals USING (airport)

ORDER BY departure_delay_percentage DESC;


-- 4.22: Route-Level Arrival Delay Analysis


SELECT
    ORIGIN,
    DEST,
    COUNT(ARR_DELAY) AS total_flights,
    SUM(ARR_DELAY >= 15) AS delayed_flights,
    ROUND(
        SUM(ARR_DELAY >= 15) * 100.0 /
        COUNT(ARR_DELAY), 2
    ) AS delayed_percentage,
    ROUND(AVG(ARR_DELAY), 2) AS avg_arrival_delay
FROM flights_2019_raw
GROUP BY ORIGIN, DEST
HAVING COUNT(ARR_DELAY) >= 5000
ORDER BY delayed_percentage DESC
LIMIT 20;



-- Section 4.23: Routes with the Highest Number of Delayed Flights

SELECT
    ORIGIN,
    DEST,
    COUNT(ARR_DELAY) AS total_flights,
    SUM(ARR_DELAY >= 15) AS delayed_flights,
    ROUND(
        SUM(ARR_DELAY >= 15) * 100.0 /
        COUNT(ARR_DELAY), 2
    ) AS delayed_percentage,
    ROUND(AVG(ARR_DELAY), 2) AS avg_arrival_delay
FROM flights_2019_raw
GROUP BY ORIGIN, DEST
HAVING COUNT(ARR_DELAY) >= 5000
ORDER BY delayed_flights DESC
LIMIT 20;



-- Section 4.25: Routes with the Highest Average Arrival Delay

SELECT
    ORIGIN,
    DEST,
    COUNT(ARR_DELAY) AS total_flights,
    SUM(ARR_DELAY >= 15) AS delayed_flights,
    ROUND(
        SUM(ARR_DELAY >= 15) * 100.0 /
        COUNT(ARR_DELAY), 2
    ) AS delayed_percentage,
    ROUND(AVG(ARR_DELAY), 2) AS avg_arrival_delay
FROM flights_2019_raw
GROUP BY ORIGIN, DEST
HAVING COUNT(ARR_DELAY) >= 5000
ORDER BY avg_arrival_delay DESC
LIMIT 20;



-- Section 4.26: CTE-Based Monthly Delay Performance Analysis

WITH monthly_performance AS (
    SELECT
        MONTH(FL_DATE) AS month_number,
        MONTHNAME(FL_DATE) AS month_name,
        COUNT(ARR_DELAY) AS total_flights,
        SUM(ARR_DELAY >= 15) AS delayed_flights,
        ROUND(
            SUM(ARR_DELAY >= 15) * 100.0 /
            COUNT(ARR_DELAY), 2
        ) AS delayed_percentage,
        ROUND(AVG(ARR_DELAY), 2) AS avg_arrival_delay
    FROM flights_2019_raw
    GROUP BY MONTH(FL_DATE), MONTHNAME(FL_DATE)
),

annual_average AS (
    SELECT
        AVG(ARR_DELAY >= 15) * 100 AS yearly_delayed_percentage
    FROM flights_2019_raw
    WHERE ARR_DELAY IS NOT NULL
)

SELECT
    m.month_number,
    m.month_name,
    m.total_flights,
    m.delayed_flights,
    m.delayed_percentage,
    ROUND(a.yearly_delayed_percentage, 2)
        AS yearly_delayed_percentage,
    ROUND(
        m.delayed_percentage - a.yearly_delayed_percentage, 2
    ) AS difference_from_yearly_average,
    m.avg_arrival_delay
FROM monthly_performance m
CROSS JOIN annual_average a
ORDER BY m.month_number;



-- Section 4.27: Monthly Airport Performance Ranking Using Window Functions

WITH monthly_airport_performance AS (
    SELECT
        MONTH(FL_DATE) AS month_number,
        MONTHNAME(FL_DATE) AS month_name,
        ORIGIN,
        COUNT(ARR_DELAY) AS total_flights,
        SUM(ARR_DELAY >= 15) AS delayed_flights,
        ROUND(
            SUM(ARR_DELAY >= 15) * 100.0 /
            COUNT(ARR_DELAY), 2
        ) AS delayed_percentage,
        ROUND(AVG(ARR_DELAY), 2) AS avg_arrival_delay
    FROM flights_2019_raw
    GROUP BY
        MONTH(FL_DATE),
        MONTHNAME(FL_DATE),
        ORIGIN
    HAVING COUNT(ARR_DELAY) >= 5000
),

airport_rankings AS (
    SELECT
        *,
        RANK() OVER (
            PARTITION BY month_number
            ORDER BY delayed_percentage DESC
        ) AS monthly_rank
    FROM monthly_airport_performance
)

SELECT *
FROM airport_rankings
WHERE monthly_rank <= 5
ORDER BY month_number, monthly_rank;



-- Section 4.28: Airline Performance Ranking Using Window Functions

WITH airline_performance AS (
    SELECT
        OP_UNIQUE_CARRIER,
        COUNT(ARR_DELAY) AS total_flights,
        SUM(ARR_DELAY >= 15) AS delayed_flights,
        ROUND(
            SUM(ARR_DELAY >= 15) * 100.0 /
            COUNT(ARR_DELAY), 2
        ) AS delayed_percentage,
        ROUND(AVG(ARR_DELAY), 2) AS avg_arrival_delay
    FROM flights_2019_raw
    GROUP BY OP_UNIQUE_CARRIER
    HAVING COUNT(ARR_DELAY) >= 5000
),

airline_rankings AS (
    SELECT
        *,
        RANK() OVER (
            ORDER BY delayed_percentage DESC
        ) AS delay_rate_rank,
        RANK() OVER (
            ORDER BY avg_arrival_delay DESC
        ) AS avg_delay_rank
    FROM airline_performance
)

SELECT *
FROM airline_rankings
ORDER BY delay_rate_rank;




-- Section 4.29: Airport Performance Compared with Overall Network Performance

WITH airport_performance AS (
    SELECT
        ORIGIN,
        COUNT(DEP_DELAY) AS total_flights,
        SUM(DEP_DELAY >= 15) AS delayed_flights,
        ROUND(
            SUM(DEP_DELAY >= 15) * 100.0 /
            COUNT(DEP_DELAY), 2
        ) AS delayed_percentage
    FROM flights_2019_raw
    GROUP BY ORIGIN
    HAVING COUNT(DEP_DELAY) >= 5000
),

network_performance AS (
    SELECT
        ROUND(
            SUM(DEP_DELAY >= 15) * 100.0 /
            COUNT(DEP_DELAY), 2
        ) AS network_delayed_percentage
    FROM flights_2019_raw
)

SELECT
    a.ORIGIN,
    a.total_flights,
    a.delayed_flights,
    a.delayed_percentage,
    n.network_delayed_percentage,
    ROUND(
        a.delayed_percentage -
        n.network_delayed_percentage, 2
    ) AS difference_from_network,
    RANK() OVER (
        ORDER BY a.delayed_percentage DESC
    ) AS airport_delay_rank
FROM airport_performance a
CROSS JOIN network_performance n
ORDER BY airport_delay_rank;

