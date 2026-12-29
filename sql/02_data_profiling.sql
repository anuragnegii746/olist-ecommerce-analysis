--data profiling
select * from olist_customers_dataset limit 5;
select 
	count(*) as total_records,
	count(distinct(customer_id)) as distinct_customer_ids,
	count(distinct(customer_unique_id)) as unique_customer
from olist_customers_dataset;

-- Calculate total repeat customers
SELECT COUNT(*) AS total_repeat_customers
FROM (
    SELECT customer_unique_id,
           COUNT(*) AS purchase_count
    FROM olist_customers_dataset
    GROUP BY customer_unique_id
    HAVING COUNT(*) > 1
) AS repeat_customers;

--Calculate repeat purchase rate
WITH total_customers AS (
    SELECT COUNT(DISTINCT customer_unique_id) AS unique_count
    FROM olist_customers_dataset
),

repeat_customer AS (
    SELECT COUNT(*) AS repeat_count
    FROM (
        SELECT customer_unique_id,
               COUNT(*)
        FROM olist_customers_dataset
        GROUP BY customer_unique_id
        HAVING COUNT(*) > 1
    ) AS repeat_customers
)
SELECT 
    unique_count,
    repeat_count,
    ROUND(repeat_count * 100.0 / unique_count, 2)
        AS repeat_purchase_rate
FROM total_customers
CROSS JOIN repeat_customer;

--Customer geographical distribution
select customer_state, count(distinct(customer_unique_id)) as unique_customers
from olist_customers_dataset
group by customer_state
order by unique_customers desc
limit 5;

--Order status distribution
select order_status, count(*) as status_count from olist_orders_dataset 
group by order_status
ORDER BY status_count DESC;

--Order fulfilment KPIs
SELECT
    COUNT(*) AS total_orders,
	round(COUNT(*) FILTER (WHERE order_status = 'delivered')*100.0/count(*),2) as delivery_success_rate,
	round(COUNT(*) FILTER (WHERE order_status = 'canceled')*100.0/count(*),2) as delivery_cancel_rate    

FROM olist_orders_dataset;

--Payment method distribution

select
	payment_type,
	count(*) as transactions,
	ROUND(SUM(payment_value)::numeric, 2) AS total_payment,
	ROUND(AVG(payment_value)::numeric, 2) AS avg_payment
from olist_order_payments_dataset
group by payment_type
ORDER BY total_payment DESC;

--payment percentage
SELECT
    payment_type,
    ROUND(SUM(payment_value)::numeric, 2) AS total_payment,
    ROUND(
        SUM(payment_value)::numeric * 100.0 /
        (SELECT SUM(payment_value)
         FROM olist_order_payments_dataset)::numeric,
        2
    ) AS contribution_pct
FROM olist_order_payments_dataset
GROUP BY payment_type
ORDER BY total_payment DESC;

--same metric but with different approach

SELECT
    payment_type,
    ROUND(SUM(payment_value)::numeric, 2) AS total_payment,
    ROUND(
        (SUM(payment_value) * 100.0 /
        SUM(SUM(payment_value)) OVER())::numeric,
        2
    ) AS contribution_pct
FROM olist_order_payments_dataset
GROUP BY payment_type
ORDER BY total_payment DESC;

--Customer review score distribution


select
	review_score,
	count(review_score) as total_reviews,
	round(count(review_score)*100.0/
		sum(count(review_score)) over()::numeric,
		2) as percentage
from olist_order_reviews_dataset
group by review_score
order by total_reviews desc;

--Customer satisfaction KPIs
SELECT
    COUNT(*) AS total_reviews,
    ROUND(AVG(review_score), 2) AS avg_rating,
    ROUND(
        COUNT(*) FILTER(WHERE review_score IN (4, 5))
        * 100.0 / COUNT(*), 2
    ) AS positive_review_pct,
    ROUND(
        COUNT(*) FILTER(WHERE review_score = 3)
        * 100.0 / COUNT(*), 2
    ) AS neutral_review_pct,
    ROUND(
        COUNT(*) FILTER(WHERE review_score IN (1, 2))
        * 100.0 / COUNT(*), 2
    ) AS negative_review_pct
FROM olist_order_reviews_dataset;


--Product category distribution

select * from olist_products_dataset limit 5

SELECT
    product_category_name,
    COUNT(DISTINCT product_id) AS total_products,
    ROUND(
        COUNT(DISTINCT product_id) * 100.0 /
        SUM(COUNT(DISTINCT product_id)) OVER(),
        2
    ) AS contribution_pct
FROM olist_products_dataset
GROUP BY product_category_name
ORDER BY total_products DESC;

--Seller geographical distribution
select
	seller_state,
	count(distinct(seller_id)) as total_sellers,
	ROUND(
        COUNT(DISTINCT seller_id) * 100.0 /
        SUM(COUNT(DISTINCT seller_id)) OVER(),
        2
    ) AS contribution_pct,
	DENSE_RANK() OVER(
    ORDER BY COUNT(DISTINCT seller_id) DESC
) AS state_rank
from olist_sellers_dataset
group by seller_state
order by total_sellers desc;

--Order item profiling
select * from olist_order_items_dataset limit 5

select
	count(*) as total_items,
	count(distinct(order_id)) as total_orders,
	COUNT(DISTINCT product_id) AS total_products_sold,
	ROUND(SUM(price)::numeric, 2) AS total_product_value,
	ROUND(SUM(freight_value)::numeric, 2) AS total_freight_value,
	ROUND(AVG(price)::numeric, 2) AS avg_item_price,
	ROUND(
    COUNT(*)::numeric / COUNT(DISTINCT order_id),
    2
	) AS avg_items_per_order,
	ROUND(
    (SUM(freight_value) * 100.0 / SUM(price))::numeric,
    2
	) AS freight_pct
from olist_order_items_dataset