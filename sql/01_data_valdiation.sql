-- checking data types
SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'public';


-- checking number of records in each table
SELECT 'customers' AS  Table_Name, COUNT(*) AS Total_Rows FROM olist_customers_dataset
UNION ALL
SELECT 'orders' AS  Table_Name, COUNT(*) AS Total_Rows FROM olist_orders_dataset
UNION ALL
SELECT 'order_items' AS  Table_Name, COUNT(*) AS Total_Rows FROM olist_order_items_dataset
UNION ALL
SELECT 'payments' AS  Table_Name, COUNT(*) AS Total_Rows FROM olist_order_payments_dataset
UNION ALL
SELECT 'order_reviews' AS  Table_Name, COUNT(*) AS Total_Rows FROM olist_order_reviews_dataset
UNION ALL
SELECT 'products' AS  Table_Name, COUNT(*) AS Total_Rows FROM olist_products_dataset
UNION ALL
SELECT 'sellers' AS  Table_Name, COUNT(*) AS Total_Rows FROM olist_sellers_dataset
UNION ALL
SELECT 'category_translation' AS  Table_Name, COUNT(*) AS Total_Rows FROM product_category_name_translation
UNION ALL
SELECT 'geolocation' AS  Table_Name, COUNT(*) AS Total_Rows FROM olist_geolocation_dataset;


SELECT COUNT(DISTINCT(customer_unique_id)) FROM olist_customers_dataset

--check missing values
SELECT * FROM olist_orders_dataset limit 2;

SELECT COUNT(*) AS total_rows,
COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer_id,
COUNT(*) FILTER (WHERE order_status IS NULL) AS missing_order_status,
COUNT(*) FILTER (WHERE order_purchase_timestamp IS NULL) AS missing_opt,
COUNT(*) FILTER (WHERE order_approved_at IS NULL) AS missing_approval,
COUNT(*) FILTER (WHERE order_delivered_carrier_date IS NULL) AS missing_carrier_date,
COUNT(*) FILTER (WHERE order_delivered_customer_date IS NULL) AS missing_customer_dated,
COUNT(*) FILTER (WHERE order_estimated_delivery_date IS NULL) AS missing_estimate_date
FROM olist_orders_dataset

--check order status distribution
SELECT order_status,COUNT(*)
FROM olist_orders_dataset
GROUP BY order_status;

--validate delivery timestamps
select count(*) as invalide_delivery_date
from olist_orders_dataset
where order_delivered_customer_date < order_delivered_carrier_date
or order_delivered_carrier_date < order_purchase_timestamp;

--check dupliacte p.k
select order_id, count(*) as record_count
from olist_orders_dataset
group by order_id
having count(*)>1;

--check reviews
select review_score, count(*) as number_of_reviews from olist_order_reviews_dataset
group by review_score;

