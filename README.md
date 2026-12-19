
# Airline Delay Analysis

## Project Overview

This project analyzes 2019 US domestic flight data to identify patterns and trends in airline delays using SQL and MySQL.

The analysis focuses on understanding flight delay performance across airlines, airports, routes, and months, while exploring major causes of delays and opportunities for operational improvement.

## Project Objectives

- Analyze overall flight delay performance.
- Compare delay patterns across airlines and airports.
- Identify routes with higher delay rates.
- Examine monthly and weekly delay trends.
- Analyze the major causes of flight delays.
- Evaluate how effectively flights recover from departure delays.

## Tools & Technologies

- MySQL
- MySQL Workbench
- SQL

## Dataset

- **Source:** Bureau of Transportation Statistics (BTS)
- **Dataset:** US Domestic Flights, 2019
- **Total records:** 7,422,037
- **Period:** January 2019 – December 2019

## Key Analytical Findings

### Overall Flight Performance
- 19.11% of flights with available arrival-delay data experienced delays of 15 minutes or more.
- Average arrival delay was 5.41 minutes.

### Monthly and Weekly Trends
- Thursday recorded the highest delayed-flight percentage at 20.86%.
- Saturday recorded the lowest at 16.71%.
- June was the worst-performing month, with a 24.70% delayed-flight rate.
- September recorded the lowest monthly delayed-flight rate at 14.05%.

### Airline Performance
- Frontier Airlines (F9) recorded the highest departure-delay rate at 25.80%.
- Alaska Airlines (AS) recorded the lowest at 16.03%.
- Southwest Airlines (WN) had the highest absolute number of delayed departures.

### Airport Performance
- MDW recorded a 26.55% departure-delay rate.
- EWR recorded a 30.21% arrival-delay rate.

### Delay Recovery
- 27.93% of late departures arrived on time or early.
- Average delay reduction among late departures was 4.99 minutes.

### Delay Causes
- Late Aircraft: 39.71%.
- Carrier: 30.61%.
- NAS: 24.03%.
- Weather: 5.51%.
- Security: 0.14%.

Late Aircraft, Carrier and NAS together accounted for 94.35% of cause-attributed delay minutes.

## Methodology

1. Data validation and missing-value investigation.
2. Exploratory analysis of flight delay performance.
3. Comparative analysis across airlines, airports and routes.
4. Delay cause analysis.
5. Advanced SQL analysis using CTEs, subqueries, joins and window functions.
6. Consolidation of business insights and recommendations.

## Project Limitations

- The analysis covers US domestic flights during 2019 only.
- Missing delay values were excluded from relevant calculations.
- Delay cause categories may overlap across individual flights.
- Minimum flight-volume thresholds were used for airport and route comparisons.
- Observed patterns do not establish causation.

## Conclusion

This project explored a large real-world flight dataset using SQL to identify patterns in airline delays and compare operational performance across multiple dimensions.

## Future Improvements

- Develop an interactive Power BI dashboard.
- Expand the analysis to additional years.
- Explore more detailed relationships between delays and operational factors.
