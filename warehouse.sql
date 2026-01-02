USE retail_dw;
USE retail_dw;
SELECT * FROM stg_customers;


-- 1. Check duplicates (Agar count > 1 hai to masla hai)
SELECT customer_id, COUNT(*) 
FROM stg_customers 
GROUP BY customer_id 
HAVING COUNT(*) > 1;



-- Valid customers ki aik nayi table banayein
CREATE TABLE dim_customers AS
SELECT DISTINCT * FROM stg_customers 
WHERE customer_id IS NOT NULL;

SELECT COUNT(*) FROM dim_customers;




-- 1. Orders Table ko Clean Karein
-- Is mein hum date ka format sahi karenge aur sirf valid orders rakhenge
CREATE TABLE fact_orders AS
SELECT 
    order_id,
    customer_id,
    -- String date ko asli Date format mein badalna
    STR_TO_DATE(order_date, '%Y-%m-%d') as order_date, 
    order_status
FROM stg_orders
WHERE order_id IS NOT NULL;

-- Sales aur Revenue Calculate Karein
-- Is table mein hum Quantity aur Unit Price ko multiply karke Total Sales nikalenge.
CREATE TABLE fact_order_items AS
SELECT 
    order_item_id,
    order_id,
    product_id,
    quantity,
    sales_amount,
    -- Revenue calculation: Total Price
    (quantity * sales_amount) AS total_price 
FROM stg_order_items
WHERE order_id IS NOT NULL;


-- Top 5 Products by Revenue
SELECT 
    p.product_name, 
    SUM(oi.quantity) as total_quantity_sold,
    ROUND(SUM(oi.total_price), 2) as total_revenue
FROM stg_products p
JOIN fact_order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC
LIMIT 5;