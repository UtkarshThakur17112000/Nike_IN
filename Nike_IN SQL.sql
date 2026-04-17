/*
🔹 🟢 BASIC BUSINESS INSIGHTS (Foundation Layer)
1 Question : Which price range contributes the highest number of products?

2 Question : What is the average price across product categories (Footwear vs Apparel)?

3 Question : Which subcategory has the highest average price?


4 Question : What is the price distribution (Low, Mid, Premium)?


5 Question : Which sport category (Lifestyle, Soccer, etc.) dominates the catalog?


🔹 🟡 INVENTORY & AVAILABILITY ANALYSIS
6 Question : What percentage of products are out of stock (OOS)?


7 Question : Which categories have the highest OOS rate?

8 Question : Which subcategories have the highest OOS rate?


9 Question : Are higher-priced products more likely to be out of stock?


10 Question : Which sizes are most frequently out of stock?


🔹 🟠 PRODUCT STRATEGY & SKU ANALYSIS
11 Question : How many unique products vs SKUs exist?


12 Question : Which products have the highest SKU density (most size variations)?

13 Question : Which subcategories have the highest product count?


14 Question : Which categories dominate the catalog?


🔹 🔵 PRICING & DISCOUNT ANALYSIS
15 Question : What percentage of products are sold at a discount?


16 Question : Which categories receive the highest discounts?

17 Question : What is the average discount percentage by subcategory?


🔹 🟣 CUSTOMER SEGMENT ANALYSIS
18 Question : Which gender segment has the highest product availability?


19 Question : Which gender segment has higher average pricing?


20 Question : Are unisex products priced higher than gender-specific products?


🔹 🔴 ADVANCED / INTERVIEW-LEVEL QUESTIONS (TOP 1%)
21 Question : Which gender segment has the highest OOS rate?


22 Question : Is there a relationship between price and availability?


23 Question : Do premium products have higher OOS rates than low-priced products?


24 Question : Do custom products (e.g., “By You”) have higher SKU density and OOS?


25 Question : What is the correlation between SKU variety (sizes per product) and availability?


*/



SELECT * FROM nike_in.nike_in;


# 1 Question : Which price range contributes the highest number of products?
SELECT
  CASE
    WHEN price_local BETWEEN 1795 AND 6854 THEN 'Bin 1: 1795-6854'
    WHEN price_local BETWEEN 6855 AND 11914 THEN 'Bin 2: 6855-11914'
    WHEN price_local BETWEEN 11915 AND 16974 THEN 'Bin 3: 11915-16974'
    WHEN price_local BETWEEN 16975 AND 22034 THEN 'Bin 4: 16975-22034'
    WHEN price_local BETWEEN 22035 AND 27095 THEN 'Bin 5: 22035-27095'
  END AS price_bucket,count(DISTINCT  product_id) as total_products 
  FROM nike_in.nike_in
  group by price_bucket
  order by total_products desc;


# 2 Question : What is the average price across product categories (Footwear vs Apparel)?
SELECT
  category,round(avg(price_local),2) as avg_price_local
  FROM (select distinct product_id,category,price_local from  nike_in.nike_in) as t1
  group by category
  order by avg_price_local desc;

# 3 Question : Which subcategory has the highest average price?
SELECT
  subcategory,round(avg(price_local),2) as avg_price_local
  FROM (select distinct product_id,subcategory,price_local from  nike_in.nike_in) as t1
  group by subcategory
  order by avg_price_local desc;

# 4 Question : What is the price distribution (Low, Mid, Premium)?
with cte as
(SELECT product_id,catalog_sku_id,price_local,
NTILE(3) OVER (ORDER BY price_local) AS price_segment from nike_in.nike_in)
select CASE
    WHEN price_segment =1 THEN 'Low'
    WHEN price_segment =2 THEN 'Mid'
    Else 'High'
  END AS price_category,count(DISTINCT  product_id) as total_products 
  FROM cte
  group by price_category
  order by total_products desc;


# 5 Question : Which sport category (Lifestyle, Soccer, etc.) dominates the catalog?
SELECT SUBSTRING_INDEX(sport_tags, '|', 1) AS sport_category,count(distinct product_id) as total_products 
from nike_in.nike_in
group by sport_category
order by total_products desc;

# 6 Question : What percentage of products are out of stock (OOS)?
select 
round(sum(case when availability_level="OOS" then 1 else 0 end)*100.0/count(*),2) as pct_oos
from nike_in.nike_in;


# 7 Question : Which categories have the highest OOS rate?
select category,
round(sum(case when availability_level="OOS" then 1 else 0 end)*100.0/count(*),2) as pct_oos
from nike_in.nike_in
group by category;

# 8 Question : Which subcategories have the highest OOS rate?
select subcategory,
round(sum(case when availability_level="OOS" then 1 else 0 end)*100.0/count(*),2) as pct_oos
from nike_in.nike_in
group by subcategory;

# 9 Question : Are higher-priced products more likely to be out of stock?
with cte as
(SELECT product_id,catalog_sku_id,price_local,availability_level,
NTILE(3) OVER (ORDER BY price_local) AS price_segment from nike_in.nike_in)
select CASE
    WHEN price_segment =1 THEN 'Low'
    WHEN price_segment =2 THEN 'Mid'
    Else 'High'
  END AS price_category,round(sum(case when availability_level="OOS" then 1 else 0 end)*100.0/count(*),2) as pct_oos
  FROM cte
  group by price_category;


# 10 Question : Which sizes are most frequently out of stock?
select category,size_label,
round(sum(case when availability_level="OOS" then 1 else 0 end)*100.0/count(*),2) as pct_oos
from nike_in.nike_in
group by category,size_label;


# 11 Question : How many unique products vs SKUs exist?
select count(DISTINCT  product_id) as total_products ,count(DISTINCT  catalog_sku_id) as total_catalog_sku_id
from nike_in.nike_in;

# 12 Question : Which products have the highest SKU density (most size variations)?
select category,
count(DISTINCT  catalog_sku_id) as total_catalog_sku_id
from nike_in.nike_in
group by category
order by total_catalog_sku_id desc;

# 13 Question : Which subcategories have the highest product count?
SELECT subcategory,count(DISTINCT  product_id) as total_products 
  FROM nike_in.nike_in
  group by subcategory
  order by total_products desc;

# 14 Question : Which categories dominate the catalog?
SELECT category,count(DISTINCT  product_id) as total_products 
  FROM nike_in.nike_in
  group by category
  order by total_products desc;

# 15 Question : What percentage of products are sold at a discount?
select 
round(sum(case when discount_pct>0 then 1 else 0 end)*100.0/count(*),2) as pct_discount_products
FROM nike_in.nike_in;

# 16 Question : Which categories receive the highest discounts?
select  category,
round(sum(case when discount_pct>0 then 1 else 0 end)*100.0/count(*),2) as pct_discount_products
FROM nike_in.nike_in
group by category;

# 17 Question : What is the average discount percentage by subcategory?
select  subcategory,
round(avg(discount_pct),2) as avg_discount_products
FROM nike_in.nike_in
group by subcategory;


# 18 Question : Which gender segment has the highest product availability?
select  gender_segment,
round(sum(case when available=1 then 1 else 0 end)*100.0/count(*),2) as avg_availability
FROM nike_in.nike_in
group by gender_segment
order by avg_availability desc;




# 19 Question : Which gender segment has higher average pricing?
select  gender_segment,
round(avg(price_local),2) as avg_price_local 
FROM nike_in.nike_in
group by gender_segment
order by avg_price_local desc;

# 20 Question : Are unisex products priced higher than gender-specific products?
select 
case when gender_segment in ("MEN|WOMEN","BOYS|GIRLS") then "Unisex"
else "Gender Specific" end as gender_category
,
round(avg(price_local),2) as avg_price_local 
FROM nike_in.nike_in
group by gender_category
order by avg_price_local desc;


# 21 Question : Which gender segment has the highest OOS rate?
select  gender_segment,
round(sum(case when availability_level="OOS" then 1 else 0 end)*100.0/count(*),2) as avg_OOS_rate
FROM nike_in.nike_in
group by gender_segment
order by avg_OOS_rate desc;


# 22 Question : Is there a relationship between price and availability?
WITH cte AS (
  SELECT
    product_id,
    price_local,
    AVG(price_local) OVER () AS avg_price_local,
    available,
    AVG(available) OVER () AS avg_available
  FROM nike_in.nike_in
)

SELECT
  ROUND(
    SUM(
      (price_local - avg_price_local) *
      (available - avg_available)
    )
    /
    (
      SQRT(SUM(POW(price_local - avg_price_local, 2))) *
      SQRT(SUM(POW(available - avg_available, 2)))
    ),
    4
  ) AS correlation_between_price_local_vs_available
FROM cte;

# 23 Question : Do premium products have higher OOS rates than low-priced products?
with cte as
(SELECT product_id,catalog_sku_id,price_local,availability_level,
NTILE(3) OVER (ORDER BY price_local) AS price_segment from nike_in.nike_in)
select CASE
    WHEN price_segment =1 THEN 'Low'
    WHEN price_segment =2 THEN 'Mid'
    Else 'Premium'
  END AS price_category,
  round(sum(case when availability_level="OOS" then 1 else 0 end)*100.0/count(*),2) as avg_OOS_rate  
  FROM cte
  group by price_category
  order by avg_OOS_rate desc;

# 24 Question : Do custom products (e.g., “By You”) have higher SKU density and OOS?
WITH product_level AS (
  SELECT 
    product_id,
    CASE 
      WHEN subcategory LIKE '%Custom%' THEN 'Custom'
      ELSE 'Non-Custom'
    END AS product_type,
    COUNT(DISTINCT catalog_sku_id) AS sku_count,
    SUM(CASE WHEN availability_level = 'OOS' THEN 1 ELSE 0 END) AS oos_skus,
    COUNT(*) AS total_skus
  FROM nike_in.nike_in
  GROUP BY product_id, product_type
)

SELECT 
  product_type,

  COUNT(*) AS total_products,

  ROUND(AVG(sku_count), 2) AS avg_sku_density,

  ROUND(SUM(oos_skus) * 100.0 / SUM(total_skus), 2) AS oos_rate

FROM product_level
GROUP BY product_type;












