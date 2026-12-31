--Customer table completenessselect
select
	count(*) AS total_records,
	count(*) filter(where customer_id is null) as missing_customer_id,
	count(*) filter(where customer_unique_id is null) as missing_unique_id,
	count(*) filter(where customer_zip_code_prefix is null) as missing_zip_code,
	count(*) filter(where customer_city is null) as missing_city,
	count(*) filter(where customer_state is null) as missing_state
from olist_customers_dataset;


--Customer table uniqueness

select
	count(*) as total_records,
	count(distinct(customer_id)) as unique_customer_ids,
	COUNT(customer_id) - COUNT(DISTINCT customer_id)
AS duplicate_customer_ids
from olist_customers_dataset

--Identify duplicate customer IDs
select * from olist_customers_dataset limit 5;
SELECT
    customer_id,
    COUNT(*) AS occurrence_count
FROM olist_customers_dataset
WHERE customer_id IS NOT NULL
GROUP BY customer_id
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC;

--composite key validity
SELECT
    order_id,
    order_item_id,
    COUNT(*) AS occurrence_count
FROM olist_order_items_dataset
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

--Check order items table completeness
select * from olist_order_items_dataset limit 5;
select
	count(*) as total_records,
	COUNT(*) FILTER (WHERE order_id IS NULL) missing_order_id, 
	COUNT(*) FILTER (WHERE order_item_id IS NULL) as missing_order_item_id,
	COUNT(*) FILTER (WHERE product_id IS NULL) as missing_product_id,
	COUNT(*) FILTER (WHERE seller_id IS NULL) as missing_seller_id,
	COUNT(*) FILTER (WHERE shipping_limit_date IS NULL) as missing_shipping_limit_date,
	COUNT(*) FILTER (WHERE price IS NULL) as missing_price,
	COUNT(*) FILTER (WHERE freight_value IS NULL) as missing_freight_value
from olist_order_items_dataset

--Check numerical validity
select
	count(*) as total_records,
	COUNT(*) FILTER (WHERE order_item_id <= 0) AS invalid_item_id,
	count(price) filter (where price<0) as negative_price,
	count(price) filter (where price=0) as zero_price,
	count(price) filter (where price>0) as positive_price,
	count(freight_value) filter (where freight_value>0) as positive_freight_value,
	count(freight_value) filter (where freight_value=0) as zero_freight_value,
	count(freight_value) filter (where freight_value<0) as negative_freight_value
from olist_order_items_dataset

--Temporal consistency check
select
    count(*) as total_orders,
    count(*) filter (where order_purchase_timestamp > order_approved_at) as invalid_approval_date,
    count(*) filter (where order_approved_at > order_delivered_carrier_date) as invalid_shipping_date,
    count(*) filter (where order_delivered_carrier_date > order_delivered_customer_date) as invalid_delivery_date,
    count(*) filter (where order_purchase_timestamp > order_estimated_delivery_date) as invalid_estimated_date
from olist_orders_dataset;

--Conditional completeness check
select * from olist_orders_dataset limit 5
select
	count(*) as total_orders,
	count(*) filter(where order_status='delivered') as delivered_orders,
	count(*) filter(where order_status='delivered' and order_delivered_customer_date is null) as missing_delivery_date,
	count(*) filter(where order_status='delivered' and order_delivered_carrier_date is null) as missing_carrier_date,
	count(*) filter(where order_status='delivered' and order_approved_at is null) as missing_approval_date
from olist_orders_dataset

--Categorical validity check
select
    order_id,
    order_status
from olist_orders_dataset
where order_status not in (
    'delivered', 'shipped', 'canceled', 'unavailable',
    'invoiced', 'processing', 'created', 'approved'
)
or order_status is null;

--Payment validity check
select
	count(*) as total_records,
	count(*) filter(where payment_value<0) as negative_payment,
	count(*) filter(where payment_value=0) as zero_payment,
	count(*) filter(where payment_installments<0) as negative_intsallments,
	count(*) filter(where payment_installments=0) as zero_intsallments,
	count(*) filter(where payment_sequential<=0) as invalid_payment_sequential
from olist_order_payments_dataset;

--Review score validity
select
	count(*) as total_reviews,
	count(*) filter(where review_score between 1 and 5) as valid_scores,
	count(*) filter(where review_score not between 1 and 5) as invalid_scores,
	count(*) filter(where review_score is null) as missing_scores
from olist_order_reviews_dataset limit 5;

--Product dimensions and weight validity
select
	count(*) as total_products,
	count(*) filter(where product_weight_g <= 0) as invalid_weight,
	count(*) filter(where product_length_cm <= 0) as invalid_length,
	count(*) filter(where product_height_cm <= 0) as invalid_height,
	count(*) filter(where product_width_cm <= 0) as invalid_width
from olist_products_dataset;

--Missing category translations
select
    d.product_category_name,
    count(*) as affected_products
from olist_products_dataset d
left join product_category_name_translation t
    on d.product_category_name = t.product_category_name
where t.product_category_name_english is null
    and d.product_category_name is not null
group by d.product_category_name
order by affected_products desc;

--Payment and order value reconciliation
