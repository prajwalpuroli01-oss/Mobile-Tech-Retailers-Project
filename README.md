# MobileTech Retailers Inc. — SQL Sales Analysis

## Project Overview
This project analyzes the historical cellphone transaction data for **MobileTech Retailers Inc.**, a nationwide cell phone distribution and retail chain across multiple US states. Using MySQL and a centralized star-schema data warehouse, this analysis answers 10 core business questions raised by senior leadership across four key domains:
* **Geographic Performance** — Identifying active markets and regional sales leaders
* **Product & Pricing Intelligence** — Benchmarking unit prices and top-performing models
* **Customer Behaviour** — Profiling high-value customers and year-over-year spending trends
* **Manufacturer & Supply Chain Insights** — Tracking competitive shifts and newly active brands

## Database Schema (Star Schema)
The `mobiletech` database consists of one central fact table and five dimension tables:
* **`FACT_TRANSACTIONS`**: Records every sales transaction (`IdModel`, `IdCustomer`, `IdLocation`, `Date`, `TotalPrice`, `Quantity`).
* **`DIM_MANUFACTURER`**: Stores manufacturer details (`IdManufacturer`, `Manufacturer_Name`).
* **`DIM_MODEL`**: Stores phone model details and pricing (`IdModel`, `Model_Name`, `Unit_Price`, `IdManufacturer`).
* **`DIM_CUSTOMER`**: Stores customer profile information (`IdCustomer`, `Customer_Name`, `Email`, `Phone`).
* **`DIM_LOCATION`**: Stores geographic details (`IdLocation`, `ZipCode`, `Country`, `State`, `City`).
* **`DIM_DATE`**: Stores calendar date dimensions (`Date`, `Year`, `Quarter`, `Month`).

## Business Questions Answered
All queries are located in [`Mobile Tech Retailers Project.sql`](./Mobile%20Tech%20Retailers%20Project.sql):
1. Which states have active customers who have purchased cellphones since 2005?
2. Which US state records the highest volume of Samsung cellphone sales?
3. How many transactions have been made for each phone model, broken down by zip code and state?
4. Which cellphone model is the most affordable, and what is its unit price?
5. What is the average selling price per model among the top 5 manufacturers by total units sold?
6. Which customers had an average spend above $500 in the year 2009, and what was their average spend?
7. Were there any phone models that consistently ranked in the top 5 by units sold across 2008, 2009, and 2010?
8. Which manufacturer ranked second in total sales revenue in 2009, and which ranked second in 2010?
9. Which manufacturers were active in 2010 but had no recorded sales in 2009?
10. For the top 100 customers by lifetime spend, what is their average annual spend, average quantity per year, and year-over-year percentage spend change?

## SQL Techniques Used
* Multi-table `INNER JOIN`s across the star schema
* Common Table Expressions (CTEs)
* Window Functions (`DENSE_RANK()`, `LAG()`, `AVG() OVER`)
* Aggregations and filtering (`GROUP BY`, `HAVING`, `SUM`, `AVG`, `COUNT`)
* Subqueries with `EXISTS` / `NOT EXISTS`
* Safe division handling with `NULLIF()`

  
