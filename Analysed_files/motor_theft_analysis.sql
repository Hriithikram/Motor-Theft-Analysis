-- Data Peek
SELECT * FROM locations;
SELECT * FROM make_details;
SELECT * FROM stolen_vehicles;

-- Cleaning Dataset
WITH cleaned_dataset AS (
	SELECT
		ROW_NUMBER() OVER(ORDER BY population ASC)::int AS "index_num",
		-- make_details
		TRIM(md.make_name) AS make_name,
		TRIM(md.make_type) AS make_type,
		-- stolen_vehicles
		REPLACE(TRIM(sv.vehicle_type), 'Stationwagon', 'Station Wagon') AS vehicle_type,
		sv.model_year,
		TRIM(sv.color) AS color,
		TO_CHAR(TRIM(sv.date_stolen)::date, 'Day') AS day_stolen,
		TO_CHAR(TRIM(sv.date_stolen)::date, 'Month') AS month_stolen,
		EXTRACT(YEAR FROM TRIM(sv.date_stolen)::date) AS year_stolen,
		-- locations
		TRIM(lo.region) AS region,
		TRIM(lo.country) AS country,
		REPLACE(TRIM(lo.population), ',', '')::int AS population,
		lo.density
	FROM
		stolen_vehicles AS sv
		LEFT JOIN make_details as md using(make_id)
		LEFT JOIN locations as lo using(location_id)
)
SELECT *
INTO TEMP TABLE stolen_vehicle
FROM cleaned_dataset
WHERE to_jsonb(cleaned_dataset) ? 'null' = false;

-- Checking Duplicates found 60 records

SELECT *
FROM (
    SELECT *,
           COUNT(*) OVER (PARTITION BY make_name, make_type, vehicle_type, model_year, color, day_stolen, month_stolen, year_stolen, region, country) AS dup_count
    FROM stolen_vehicle
) t
WHERE dup_count > 1;

-- Deleted 30 duplicate records

DELETE FROM stolen_vehicle t1
USING stolen_vehicle t2
WHERE t1.ctid < t2.ctid
  AND t1.make_name = t2.make_name
  AND t1.make_type = t2.make_type
  AND t1.vehicle_type = t2.vehicle_type
  AND t1.model_year = t2.model_year
  AND t1.color = t2.color
  AND t1.day_stolen = t2.day_stolen
  AND t1.month_stolen = t2.month_stolen
  AND t1.year_stolen = t2.year_stolen
  AND t1.region = t2.region
  AND t1.country = t2.country;

-- Final Cleaned Records with 4,523 rows
SELECT * FROM stolen_vehicle;

-- Recommended Analysis

/* 

	What day of the week are vehicles most often and least often stolen?

		- Most Stolen: Monday with count of 762
		- Least Stolen: Saturday with count of 574

*/

WITH stolen_counts AS (
	SELECT 
		day_stolen,
		COUNT(*) AS stolen_count
	FROM
		stolen_vehicle
	GROUP BY
		day_stolen
)
SELECT
	*,
	DENSE_RANK() OVER(ORDER BY stolen_count DESC)
FROM
	stolen_counts


/*
	
	What types of vehicles are most often and least often stolen? Does this vary by region?

	- Region: Auckland
		- Most stolen: Saloon (324)
		- Least stolen: Mobile Machine (2)

	- Region: Bay of Plenty
		- Most stolen: Utility (100)
		- Least stolen: Mobile Home - Light (1)

	- Region: Caterbury
		- Most stolen: Station wagon (164)
		- Least stolen: Heavy van (1)

	- Region: Gisborne
		- Most stolen: Saloon (41)
		- Least stolen: Flat Deck Truck (1)

	- Region: Hawke's Bay
		- Most stolen: Trailer (23)
		- Least stolen: Moped (1)

	- Region: Manawatū-Whanganui
		- Most stolen: Station Wagon (29)
		- Least stolen: Truck (1)

	- Region: Nelson
		- Most stolen: Trailer (19)
		- Least stolen: Heavy van (1)

	- Region: Northland
		- Most stolen: Station wagon (68)
		- Least stolen: Light Bus (1)

	- Region: Otago
		- Most stolen: Station wagon (31)
		- Least stolen: Trail Bike (1)

	- Region: Southland
		- Most stolen: Station wagon (9)
		- Least stolen: Caravan (1)

	- Region: Taranaki
		- Most stolen: Station wagon (23)
		- Least stolen: Mobile Home - Light (2)

	- Region: Waikato
		- Most stolen: Saloon (80)
		- Least stolen: Cab and Chassis only (1)

	- Region: Wellington
		- Most stolen: Station wagon (91)
		- Least stolen: Heavy van (1)
		
*/

WITH vehicles_region AS (
	SELECT
	    region,
	    vehicle_type,
	    COUNT(*) AS stolen_count,
	    DENSE_RANK() OVER (PARTITION BY region ORDER BY COUNT(*) DESC) AS rank_in_region_top,
	    DENSE_RANK() OVER (PARTITION BY region ORDER BY COUNT(*) ASC) AS rank_in_region_bottom
	FROM stolen_vehicle
	GROUP BY region, vehicle_type
	ORDER BY region, stolen_count DESC
)
SELECT
	region,
	vehicle_type,
	stolen_count
FROM
	vehicles_region
WHERE
	rank_in_region_top <= 2 OR rank_in_region_bottom <= 2


/* 

	What is the average age of the vehicles that are stolen? Does this vary based on the vehicle type?

	- The average age of stolen vehicles ranges from 4 years to 64 years, and it does vary by vehicle type

*/

SELECT
	vehicle_type,
	ROUND(AVG(year_stolen - model_year)) AS avg_year,
	DENSE_RANK() OVER(ORDER BY ROUND(AVG(year_stolen - model_year)) DESC)
FROM
	stolen_vehicle
GROUP BY
	vehicle_type;

/*

	Which regions have the most and least number of stolen vehicles? What are the characteristics of the regions?

	- Auckland with the highest stolen counts of 1,624
	- Southland with the least stolen counts of 26

*/

WITH most_least_stolen AS (
    SELECT
        region,
        COUNT(*) AS stolen_count,
        DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS top_rank,
        DENSE_RANK() OVER (ORDER BY COUNT(*) ASC) AS bottom_rank
    FROM stolen_vehicle
    GROUP BY region
)
SELECT
    region,
    stolen_count
FROM most_least_stolen
WHERE top_rank <= 3 OR bottom_rank <= 3
ORDER BY stolen_count DESC;
