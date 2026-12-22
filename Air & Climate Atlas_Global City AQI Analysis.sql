-----------------------------Air & Climate Atlas: Global City AQI Analysis (2022–2026)----------------------------------------
==============================================================================================================================
SELECT * FROM GLOBAL_CITY_AQI;

--How many records are in the dataset?
SELECT COUNT(*) AS total_records
FROM GLOBAL_CITY_AQI;

--2. How many distinct cities, countries, and regions are represented?
SELECT COUNT(DISTINCT city) AS cities,
       COUNT(DISTINCT country) AS countries,
       COUNT(DISTINCT region) AS regions
FROM GLOBAL_CITY_AQI;

--3. What date range does the dataset cover?
SELECT MIN(TO_DATE(date_, 'YYYY-MM-DD')) AS first_date,
       MAX(TO_DATE(date_, 'YYYY-MM-DD')) AS last_date
FROM GLOBAL_CITY_AQI;

--4. How many records does each country have?
SELECT country, COUNT(*) AS record_count
FROM GLOBAL_CITY_AQI
GROUP BY country
ORDER BY record_count DESC;

--5. Which cities have the most records?
SELECT city, country, COUNT(*) AS record_count
FROM GLOBAL_CITY_AQI
GROUP BY city, country
ORDER BY record_count DESC
FETCH FIRST 10 ROWS ONLY;

--6. What is the average US AQI by city?
SELECT city, country, ROUND(AVG(us_aqi_mean), 2) AS avg_us_aqi
FROM GLOBAL_CITY_AQI
GROUP BY city, country
ORDER BY avg_us_aqi DESC;

--7. What are the 10 cities with the highest average US AQI?
SELECT city, country, ROUND(AVG(us_aqi_mean), 2) AS avg_us_aqi
FROM GLOBAL_CITY_AQI
GROUP BY city, country
ORDER BY avg_us_aqi DESC
FETCH FIRST 10 ROWS ONLY;

--8. What are the 10 cities with the lowest average US AQI?
SELECT city, country, ROUND(AVG(us_aqi_mean), 2) AS avg_us_aqi
FROM GLOBAL_CITY_AQI
GROUP BY city, country
ORDER BY avg_us_aqi
FETCH FIRST 10 ROWS ONLY;

--9. How many records fall into each AQI category?
SELECT aqi_category, COUNT(*) AS record_count
FROM GLOBAL_CITY_AQI
GROUP BY aqi_category
ORDER BY record_count DESC;

--10. What percentage of records belong to each AQI category?
SELECT aqi_category,
       COUNT(*) AS record_count,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS percent_of_records
FROM GLOBAL_CITY_AQI
GROUP BY aqi_category
ORDER BY record_count DESC;

--11. What is the average US AQI by year?
SELECT year, ROUND(AVG(us_aqi_mean), 2) AS avg_us_aqi
FROM GLOBAL_CITY_AQI
GROUP BY year
ORDER BY year;

--12. What is the average US AQI by month across all years?
SELECT month, ROUND(AVG(us_aqi_mean), 2) AS avg_us_aqi
FROM GLOBAL_CITY_AQI
GROUP BY month
ORDER BY month;

--13. Which month has the highest average US AQI in each year?
SELECT year, month, avg_us_aqi
FROM (
    SELECT year, month,
           ROUND(AVG(us_aqi_mean), 2) AS avg_us_aqi,
           ROW_NUMBER() OVER (
               PARTITION BY year
               ORDER BY AVG(us_aqi_mean) DESC
           ) AS rn
    FROM GLOBAL_CITY_AQI
    GROUP BY year, month
)
WHERE rn = 1
ORDER BY year;

--14. What is the average AQI for each day of the week?
SELECT day_of_week,
       ROUND(AVG(us_aqi_mean), 2) AS avg_us_aqi
FROM GLOBAL_CITY_AQI
GROUP BY day_of_week
ORDER BY avg_us_aqi DESC;

--15. Which city has the highest single-day US AQI?
SELECT city, country, date_, us_aqi_max, aqi_category
FROM GLOBAL_CITY_AQI
WHERE us_aqi_max = (SELECT MAX(us_aqi_max) FROM GLOBAL_CITY_AQI);

--16. Which cities have the most days with US AQI above 100?
SELECT city, country, COUNT(*) AS days_above_100
FROM GLOBAL_CITY_AQI
WHERE us_aqi_mean > 100
GROUP BY city, country
ORDER BY days_above_100 DESC;

--17. What is the average PM2.5 and PM10 level by region?
SELECT region,
       ROUND(AVG(pm2_5_mean), 2) AS avg_pm2_5,
       ROUND(AVG(pm10_mean), 2) AS avg_pm10
FROM GLOBAL_CITY_AQI
GROUP BY region
ORDER BY avg_pm2_5 DESC;

--18. Which cities have the highest average PM2.5?
SELECT city, country, ROUND(AVG(pm2_5_mean), 2) AS avg_pm2_5
FROM GLOBAL_CITY_AQI
GROUP BY city, country
ORDER BY avg_pm2_5 DESC
FETCH FIRST 10 ROWS ONLY;

--19. What is the average level of each recorded pollutant?
SELECT ROUND(AVG(pm2_5_mean), 2) AS avg_pm2_5,
       ROUND(AVG(pm10_mean), 2) AS avg_pm10,
       ROUND(AVG(nitrogen_dioxide_mean), 2) AS avg_no2,
       ROUND(AVG(ozone_mean), 2) AS avg_ozone,
       ROUND(AVG(carbon_monoxide_mean), 2) AS avg_co,
       ROUND(AVG(sulphur_dioxide_mean), 2) AS avg_so2
FROM GLOBAL_CITY_AQI;

--20. How does average AQI change with temperature band?
SELECT CASE
           WHEN temperature_2m_mean < 10 THEN 'Below 10 C'
           WHEN temperature_2m_mean < 20 THEN '10 to <20 C'
           WHEN temperature_2m_mean < 30 THEN '20 to <30 C'
           ELSE '30 C or above'
       END AS temperature_band,
       COUNT(*) AS record_count,
       ROUND(AVG(us_aqi_mean), 2) AS avg_us_aqi
FROM GLOBAL_CITY_AQI
GROUP BY CASE
           WHEN temperature_2m_mean < 10 THEN 'Below 10 C'
           WHEN temperature_2m_mean < 20 THEN '10 to <20 C'
           WHEN temperature_2m_mean < 30 THEN '20 to <30 C'
           ELSE '30 C or above'
         END
ORDER BY avg_us_aqi DESC;

--21. What is the average AQI by rainfall band?
SELECT CASE
           WHEN precipitation_sum = 0 THEN 'No rain'
           WHEN precipitation_sum < 5 THEN 'Light rain'
           WHEN precipitation_sum < 20 THEN 'Moderate rain'
           ELSE 'Heavy rain'
       END AS rainfall_band,
       COUNT(*) AS record_count,
       ROUND(AVG(us_aqi_mean), 2) AS avg_us_aqi
FROM GLOBAL_CITY_AQI
GROUP BY CASE
           WHEN precipitation_sum = 0 THEN 'No rain'
           WHEN precipitation_sum < 5 THEN 'Light rain'
           WHEN precipitation_sum < 20 THEN 'Moderate rain'
           ELSE 'Heavy rain'
         END
ORDER BY avg_us_aqi DESC;

--22. How does average AQI vary with relative humidity?
SELECT CASE
           WHEN relative_humidity_2m_mean < 40 THEN 'Below 40%'
           WHEN relative_humidity_2m_mean < 60 THEN '40 to <60%'
           WHEN relative_humidity_2m_mean < 80 THEN '60 to <80%'
           ELSE '80% or above'
       END AS humidity_band,
       COUNT(*) AS record_count,
       ROUND(AVG(us_aqi_mean), 2) AS avg_us_aqi
FROM GLOBAL_CITY_AQI
GROUP BY CASE
           WHEN relative_humidity_2m_mean < 40 THEN 'Below 40%'
           WHEN relative_humidity_2m_mean < 60 THEN '40 to <60%'
           WHEN relative_humidity_2m_mean < 80 THEN '60 to <80%'
           ELSE '80% or above'
         END
ORDER BY avg_us_aqi DESC;

--23. How closely do US AQI and European AQI averages compare by region?
SELECT region,
       ROUND(AVG(us_aqi_mean), 2) AS avg_us_aqi,
       ROUND(AVG(european_aqi_mean), 2) AS avg_european_aqi,
       ROUND(AVG(us_aqi_mean - european_aqi_mean), 2) AS avg_difference
FROM GLOBAL_CITY_AQI
GROUP BY region
ORDER BY avg_difference DESC;

--24. Which records have the largest difference between US AQI and European AQI?
SELECT city, country, date_,
       us_aqi_mean, european_aqi_mean,
       ROUND(ABS(us_aqi_mean - european_aqi_mean), 2) AS aqi_difference
FROM GLOBAL_CITY_AQI
ORDER BY aqi_difference DESC
FETCH FIRST 20 ROWS ONLY;

--25. Which cities have the biggest difference between their highest and average AQI?
SELECT city, country,
       ROUND(MAX(us_aqi_max) - AVG(us_aqi_mean), 2) AS peak_vs_average_gap
FROM GLOBAL_CITY_AQI
GROUP BY city, country
ORDER BY peak_vs_average_gap DESC
FETCH FIRST 10 ROWS ONLY;

--26. What are the highest AQI days in each city?
SELECT city, country, date_, us_aqi_max
FROM (
    SELECT city, country, date_, us_aqi_max,
           ROW_NUMBER() OVER (
               PARTITION BY city, country
               ORDER BY us_aqi_max DESC
           ) AS rn
    FROM GLOBAL_CITY_AQI
)
WHERE rn = 1
ORDER BY us_aqi_max DESC;

--27. What is the daily AQI change within each city?
SELECT city, country, date_, us_aqi_mean,
       us_aqi_mean - LAG(us_aqi_mean) OVER (
           PARTITION BY city, country
           ORDER BY TO_DATE(date_, 'YYYY-MM-DD')
       ) AS change_from_previous_record
FROM GLOBAL_CITY_AQI
ORDER BY city, TO_DATE(date_, 'YYYY-MM-DD');

--28. What is the seven-record rolling average AQI for each city?
SELECT city, country, date_, us_aqi_mean,
       ROUND(AVG(us_aqi_mean) OVER (
           PARTITION BY city, country
           ORDER BY TO_DATE(date_, 'YYYY-MM-DD')
           ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
       ), 2) AS rolling_7_record_avg
FROM GLOBAL_CITY_AQI
ORDER BY city, TO_DATE(date_, 'YYYY-MM-DD');

--29. Are any city and date combinations duplicated?
SELECT city, country, date_, COUNT(*) AS duplicate_count
FROM GLOBAL_CITY_AQI
GROUP BY city, country, date_
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;

--30. Which important fields contain missing values?
SELECT COUNT(*) AS total_rows,
       SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS missing_city,
       SUM(CASE WHEN date_ IS NULL THEN 1 ELSE 0 END) AS missing_date,
       SUM(CASE WHEN us_aqi_mean IS NULL THEN 1 ELSE 0 END) AS missing_us_aqi,
       SUM(CASE WHEN pm2_5_mean IS NULL THEN 1 ELSE 0 END) AS missing_pm2_5,
       SUM(CASE WHEN temperature_2m_mean IS NULL THEN 1 ELSE 0 END) AS missing_temperature
FROM GLOBAL_CITY_AQI;