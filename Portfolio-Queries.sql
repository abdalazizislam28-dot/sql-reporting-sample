-- SQL sample: coverage and child mortality, public World Bank data
-- Independent portfolio sample by Abdelaziz Elagmy. Not client work.
-- Tables: country_year(iso3, country, region, subregion, year, dtp3, mcv1, u5)
--         region_lookup(region, world_bank_income_group)

-- Q1 [Filtering] Which countries still had DTP3 coverage below 80% in 2024?
SELECT country, region, dtp3, u5 FROM country_year WHERE year = 2024 AND dtp3 < 80 ORDER BY dtp3 ASC LIMIT 10;

-- Q2 [Grouping] How does average coverage and child mortality compare across regions in 2024?
SELECT region, COUNT(*) AS countries, ROUND(AVG(dtp3),1) AS avg_dtp3, ROUND(AVG(u5),1) AS avg_u5 FROM country_year WHERE year = 2024 GROUP BY region ORDER BY avg_dtp3 DESC;

-- Q3 [Self join] Which countries improved DTP3 coverage the most between 2000 and 2024?
SELECT a.country, a.dtp3 AS dtp3_2000, b.dtp3 AS dtp3_2024, ROUND(b.dtp3 - a.dtp3,1) AS gain FROM country_year a JOIN country_year b ON a.iso3 = b.iso3 AND a.year = 2000 AND b.year = 2024 WHERE a.dtp3 IS NOT NULL AND b.dtp3 IS NOT NULL ORDER BY gain DESC LIMIT 10;

-- Q4 [Window function] Where does each country rank on under-5 mortality inside its own region in 2024?
SELECT region, country, u5, RANK() OVER (PARTITION BY region ORDER BY u5 DESC) AS rank_in_region FROM country_year WHERE year = 2024 ORDER BY region, rank_in_region LIMIT 15;

-- Q5 [Aggregate with HAVING] Which regions raised coverage by more than 15 points since 2000?
SELECT region, ROUND(AVG(CASE WHEN year = 2000 THEN dtp3 END),1) AS avg_2000, ROUND(AVG(CASE WHEN year = 2024 THEN dtp3 END),1) AS avg_2024 FROM country_year WHERE year IN (2000, 2024) GROUP BY region HAVING avg_2024 - avg_2000 > 15 ORDER BY avg_2024 - avg_2000 DESC;

-- Q6 [CTE with LAG] What was the year-on-year change in global average coverage?
WITH yearly AS (SELECT year, ROUND(AVG(dtp3),1) AS avg_dtp3 FROM country_year GROUP BY year) SELECT year, avg_dtp3, ROUND(avg_dtp3 - LAG(avg_dtp3) OVER (ORDER BY year),1) AS change FROM yearly ORDER BY year;

-- Q7 [Join to a lookup] Which income groups carry the lowest coverage in 2024?
SELECT r.world_bank_income_group, COUNT(*) AS countries, ROUND(AVG(c.dtp3),1) AS avg_dtp3 FROM country_year c JOIN region_lookup r ON r.region = c.region WHERE c.year = 2024 GROUP BY r.world_bank_income_group ORDER BY avg_dtp3 ASC;

