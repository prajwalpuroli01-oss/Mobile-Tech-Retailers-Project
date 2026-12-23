create database mobiletech;
use mobiletech;

-- Q1	Which states have active customers who have purchased cellphones since 2005?

select distinct l.`State`
from FACT_TRANSACTIONS as f
inner join DIM_LOCATION as l on l.IdLocation = f.IdLocation
where f.`Date` >= '2005-01-01'
order by l.`State`
;

/*

Q2	Which US state records the highest volume of Samsung cellphone sales?
*/

select l.`State`,
       sum(f.Quantity) as samsung_units_sold
from FACT_TRANSACTIONS as f
inner join DIM_MODEL as mo
    on mo.IdModel = f.IdModel
inner join DIM_MANUFACTURER as ma
    on ma.IdManufacturer = mo.IdManufacturer
inner join DIM_LOCATION as l
    on l.IdLocation = f.IdLocation
where ma.Manufacturer_Name = 'Samsung'
group by l.`State`
order by samsung_units_sold desc
limit 1
;

/*

Q3	How many transactions have been made for each phone model, broken down by zip code and state?
*/

select mo.Model_Name, l.ZipCode, l.`State`,
       count(*) as transaction_count
from FACT_TRANSACTIONS as f
inner join DIM_MODEL as mo on mo.IdModel = f.IdModel
inner join DIM_LOCATION as l on l.IdLocation = f.IdLocation
group by mo.Model_Name, l.ZipCode, l.`State`
order by l.`State`, l.ZipCode, mo.Model_Name
;

/*

Q4	Which cellphone model is the most affordable, and what is its unit price?
*/

select Model_Name, Unit_Price
from DIM_MODEL
order by Unit_Price asc
limit 1
;

/*

Q5	What is the average selling price per model among the top 5 manufacturers by total units sold?
*/

with manufacturer_units as (
    select mo.IdManufacturer, sum(f.Quantity) as total_units_sold
    from FACT_TRANSACTIONS as f
    inner join DIM_MODEL as mo on mo.IdModel = f.IdModel
    group by mo.IdManufacturer), top_manufacturers AS (
    select IdManufacturer, total_units_sold
    from manufacturer_units
    order by total_units_sold desc, IdManufacturer
    limit 5)
select ma.Manufacturer_Name, mo.Model_Name,
       round(avg(f.TotalPrice / nullif(f.Quantity, 0)), 2) as average_unit_selling_price,tm.total_units_sold AS manufacturer_total_units
from top_manufacturers as tm
inner join DIM_MANUFACTURER as ma on ma.IdManufacturer = tm.IdManufacturer
inner join DIM_MODEL as mo on mo.IdManufacturer = tm.IdManufacturer
inner join FACT_TRANSACTIONS as f on f.IdModel = mo.IdModel
group by ma.Manufacturer_Name, mo.Model_Name, tm.total_units_sold
order by tm.total_units_sold desc, ma.Manufacturer_Name, mo.Model_Name
;

/*

Q6	Which customers had an average spend above $500 in the year 2009, and what was their average spend?
*/

select c.IdCustomer, c.Customer_Name,
       round(avg(f.TotalPrice), 2) as average_spend
from FACT_TRANSACTIONS as f
inner join DIM_CUSTOMER as c on c.IdCustomer = f.IdCustomer
where year(f.`Date`) = 2009
group by c.IdCustomer, c.Customer_Name
having avg(f.TotalPrice) > 500
order by average_spend desc, c.Customer_Name
;

/*

Q7	Were there any phone models that consistently ranked in the top 5 by units sold across 2008, 2009, and 2010?
*/

with annual_model_units as (
    select year(f.`Date`) as sales_year, f.IdModel,
           sum(f.Quantity) as units_sold
    from FACT_TRANSACTIONS as f
    where year(f.`Date`) IN (2008, 2009, 2010)
    group by year(f.`Date`), f.IdModel), ranked_models as (
    select *,dense_rank() over (partition by sales_year order by units_sold desc) as sales_rank
    from annual_model_units), evergreen_models as 
   (select IdModel
    from ranked_models
    where sales_rank <= 5
    group by IdModel
    having count(distinct sales_year) = 3)
select mo.Model_Name, r.sales_year, r.units_sold, r.sales_rank
from ranked_models as r
inner join evergreen_models as e on e.IdModel = r.IdModel
inner join DIM_MODEL as mo on mo.IdModel = r.IdModel
where r.sales_rank <= 5
order by mo.Model_Name, r.sales_year
;

/*

Q8	Which manufacturer ranked second in total sales revenue in 2009, and which ranked second in 2010?
*/

with annual_manufacturer_revenue as (
    select year(f.`Date`) as sales_year, ma.Manufacturer_Name,
           sum(f.TotalPrice) as total_revenue
    from FACT_TRANSACTIONS as f
    inner join DIM_MODEL as mo on mo.IdModel = f.IdModel
    JOIN DIM_MANUFACTURER AS ma ON ma.IdManufacturer = mo.IdManufacturer
    where year(f.`Date`) in (2009, 2010)
    group by year(f.`Date`), ma.Manufacturer_Name), ranked_manufacturers as (
    select *,dense_rank() over (partition by sales_year order by total_revenue desc) as revenue_rank
    from annual_manufacturer_revenue)
select sales_year, Manufacturer_Name, total_revenue
from ranked_manufacturers
where revenue_rank = 2
order by sales_year, Manufacturer_Name
;

/*

Q9	Which manufacturers were active in 2010 but had no recorded sales in 2009?
*/

select ma.Manufacturer_Name
from DIM_MANUFACTURER as ma
where exists (
    select 1
    from FACT_TRANSACTIONS as f
    inner join DIM_MODEL as mo on mo.IdModel = f.IdModel
    where mo.IdManufacturer = ma.IdManufacturer
      and year(f.`Date`) = 2010)
and not exists (
    select 1
    from FACT_TRANSACTIONS as f
    inner join DIM_MODEL as mo on mo.IdModel = f.IdModel
    where mo.IdManufacturer = ma.IdManufacturer
      and year(f.`Date`) = 2009)
order by ma.Manufacturer_Name
;

/*

Q10	For the top 100 customers by lifetime spend, what is their average annual spend, average quantity per year, 
and how has their spend changed year-over-year as a percentage?
*/

with customer_lifetime_spend as (
    select IdCustomer, sum(TotalPrice) as lifetime_spend
    from FACT_TRANSACTIONS
    group by IdCustomer), top_100_customers as (
    select IdCustomer, lifetime_spend
    from customer_lifetime_spend
    order by lifetime_spend desc, IdCustomer
    limit 100), customer_annual as (
    select f.IdCustomer,
           year(f.`Date`) as sales_year,
           sum(f.TotalPrice) as annual_spend,
           sum(f.Quantity) as annual_quantity
    from FACT_TRANSACTIONS as f
    inner join top_100_customers as t on t.IdCustomer = f.IdCustomer
    group by f.IdCustomer, year(f.`Date`)),
    annual_with_prior as (select ca.*,lag(ca.annual_spend) over ( partition by ca.IdCustomer order by ca.sales_year) as prior_year_spend
    from customer_annual as ca)
select c.IdCustomer, c.Customer_Name, awp.sales_year, awp.annual_spend, awp.annual_quantity,
       round(avg(awp.annual_spend) over (partition by awp.IdCustomer), 2) as average_annual_spend,
       round(avg(awp.annual_quantity) over (partition by awp.IdCustomer), 2) as average_quantity_per_year,
       round(100.0 * (awp.annual_spend - awp.prior_year_spend)/ nullif(awp.prior_year_spend, 0), 2) as spend_change_yoy_percent
from annual_with_prior as awp
inner join top_100_customers as t on t.IdCustomer = awp.IdCustomer
inner join DIM_CUSTOMER as c on c.IdCustomer = awp.IdCustomer
order by t.lifetime_spend desc, c.Customer_Name, awp.sales_year
;

/*