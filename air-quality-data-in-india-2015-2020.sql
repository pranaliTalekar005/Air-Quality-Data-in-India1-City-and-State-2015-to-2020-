create database air_quality;
use air_quality;

select * from city_clean limit 5;

/*Q.1) Top 10 most polluted cities*/
select City,round(avg(AQI),2) as avg_aqi from city_clean group by City order by avg_aqi desc limit 10;

/*Q.2)Top 5 cleanest cities*/
select City,round(avg(AQI),2) as avg_aqi from city_clean group by City order by avg_aqi asc limit 5;

/*Q.3)Yearly average AQI with change vs previous year*/
DESCRIBE city_clean;      

SELECT Year, avg_aqi,
       ROUND(avg_aqi - LAG(avg_aqi) OVER (ORDER BY Year), 2) AS change_previous_year
FROM (SELECT Year, ROUND(AVG(AQI), 2) AS avg_aqi
      FROM city_clean
      GROUP BY Year) t;
     
#Q.4)Average AQI by season
select season,round(avg(AQI),0) as avg_aqi from city_clean group by season order by avg_aqi desc;    
	
#Q.5)AQI bucket distribution with %
select AQI_Bucket,count(*) as days, round(100*count(*)/sum(count(*))
 over(),1)as pct from city_clean group by AQI_Bucket order by days desc;    
 
 #Q.6)Worst day for each city
 select City,Date,AQI from(select City, Date,AQI,row_number() over(partition by City order by AQI ) as rn
 from city_clean)x where rn=1 ORDER BY AQI DESC;

#Q.7)Most polluted station in each city
SELECT City, StationName, avg_aqi
FROM (SELECT City, StationName, ROUND(AVG(AQI),0) AS avg_aqi,
             RANK() OVER (PARTITION BY City ORDER BY AVG(AQI) DESC) AS rnk
      FROM station_merged
      GROUP BY City, StationName) t
WHERE rnk = 1
ORDER BY avg_aqi DESC;

#Q.8)Lockdown impact (Mar-Jun 2019 vs 2020)
SELECT City,
       ROUND(AVG(CASE WHEN Year = 2019 THEN AQI END),0) AS aqi_2019,
       ROUND(AVG(CASE WHEN Year = 2020 THEN AQI END),0) AS aqi_2020,
       ROUND((AVG(CASE WHEN Year = 2020 THEN AQI END)
            - AVG(CASE WHEN Year = 2019 THEN AQI END))
            / AVG(CASE WHEN Year = 2019 THEN AQI END) * 100, 1) AS pct_change
FROM city_clean
WHERE Month BETWEEN 3 AND 6 AND Year IN (2019, 2020)
GROUP BY City
ORDER BY pct_change;

#Q.9)Cities with the most "Severe" days
select City,count(*) as severe_days from city_clean where AQI_Bucket = 'Severe'
GROUP BY City
ORDER BY severe_days DESC
LIMIT 10;

#Q.10)Longest streaks of very poor air (AQI > 300)
WITH t AS (
  SELECT City, Date,
         ROW_NUMBER() OVER (PARTITION BY City ORDER BY Date) AS rn
  FROM city_clean
  WHERE AQI > 300
),
g AS (
  SELECT City, Date, DATE_SUB(Date, INTERVAL rn DAY) AS grp FROM t
)
SELECT City, COUNT(*) AS streak_days, MIN(Date) AS start_date, MAX(Date) AS end_date
FROM g
GROUP BY City, grp
ORDER BY streak_days DESC
LIMIT 10;