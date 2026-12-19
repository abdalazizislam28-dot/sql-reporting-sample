# SQL reporting sample: coverage and child mortality

**Practice sample.** Seven queries against a country-year dataset, built from public World Bank data and kept by Abdelaziz Elagmy as a work sample to show how he writes SQL. It is not client work and contains no private or client data.

`Portfolio-Queries.sql` holds the seven queries. `Portfolio-Query-Results.xlsx` holds one sheet per query: the question, the query itself, and the rows it returned.

**Tables:**

- `country_year(iso3, country, region, subregion, year, dtp3, mcv1, u5)` — DTP3 and measles (MCV1) coverage and under-5 mortality per 1,000 live births, one row per country-year
- `region_lookup(region, world_bank_income_group)` — region to World Bank income group

**Source:** World Bank World Development Indicators, accessed December 2026 (`SH.IMM.IDPT`, `SH.IMM.MEAS`, `SH.DYN.MORT`).

## The seven queries

| # | Question it answers | Technique |
|---|---|---|
| Q1 | Which countries still had DTP3 coverage below 80% in 2024? | Filtering with `WHERE`, sorted and limited |
| Q2 | How do average coverage and child mortality compare across regions in 2024? | `GROUP BY` with `COUNT` and `AVG` |
| Q3 | Which countries improved DTP3 coverage the most between 2000 and 2024? | Self join of the table to itself, one alias per year |
| Q4 | Where does each country rank on under-5 mortality inside its own region in 2024? | Window function, `RANK() OVER (PARTITION BY region ...)` |
| Q5 | Which regions raised coverage by more than 15 points since 2000? | Conditional aggregation with `CASE WHEN`, filtered with `HAVING` |
| Q6 | What was the year-on-year change in global average coverage? | CTE, then `LAG()` over the yearly series |
| Q7 | Which income groups carry the lowest coverage in 2024? | Join to a lookup table and aggregate by the lookup's group |

## How to read the results workbook

Each sheet follows the same shape: the question as the sheet title, the technique, the query, then the result table with its column headers. The queries are written for a standard SQL engine (PostgreSQL syntax; `ROUND`, `AVG`, `CASE`, `RANK`, `LAG`).

## Notes on honesty

- The result sheets were produced on a small extract of the panel (about a dozen countries across the five regions) so the sample stays self-contained. The numbers illustrate the shape of the output; they are not the full 195-country panel and should not be read as global figures.
- The data is public World Bank data, not an official World Bank product, and the sample is not affiliated with or endorsed by the World Bank, WHO or UNICEF.
- The queries describe association, not causation. Income, health-system capacity and geography shape both coverage and mortality and are not controlled for here.
