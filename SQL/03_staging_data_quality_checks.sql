USE Olist_Ecommerce_Analytics;
GO

/* =====================================================
   1. Duplicate Key Checks
   ===================================================== */

-- Customers: customer_id should be unique
SELECT 
    customer_id,
    COUNT(*) AS duplicate_count
FROM stg_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Orders: order_id should be unique
SELECT 
    order_id,
    COUNT(*) AS duplicate_count
FROM stg_orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Products: product_id should be unique
SELECT 
    product_id,
    COUNT(*) AS duplicate_count
FROM stg_products
GROUP BY product_id
HAVING COUNT(*) > 1;

-- Sellers: seller_id should be unique
SELECT 
    seller_id,
    COUNT(*) AS duplicate_count
FROM stg_sellers
GROUP BY seller_id
HAVING COUNT(*) > 1;


/* =====================================================
   2. Missing Value Checks
   ===================================================== */

-- Orders missing date checks
SELECT
    SUM(CASE WHEN order_approved_at IS NULL THEN 1 ELSE 0 END) AS missing_order_approved_at,
    SUM(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 ELSE 0 END) AS missing_carrier_delivery_date,
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS missing_customer_delivery_date
FROM stg_orders;

-- Products missing values
SELECT
    SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END) AS missing_product_category,
    SUM(CASE WHEN product_weight_g IS NULL THEN 1 ELSE 0 END) AS missing_product_weight,
    SUM(CASE WHEN product_length_cm IS NULL THEN 1 ELSE 0 END) AS missing_product_length,
    SUM(CASE WHEN product_height_cm IS NULL THEN 1 ELSE 0 END) AS missing_product_height,
    SUM(CASE WHEN product_width_cm IS NULL THEN 1 ELSE 0 END) AS missing_product_width
FROM stg_products;

-- Review comments missing values
SELECT
    SUM(CASE WHEN review_comment_title IS NULL THEN 1 ELSE 0 END) AS missing_review_title,
    SUM(CASE WHEN review_comment_message IS NULL THEN 1 ELSE 0 END) AS missing_review_message
FROM stg_order_reviews;


/* =====================================================
   3. Order Status Check
   ===================================================== */

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM stg_orders
GROUP BY order_status
ORDER BY total_orders DESC;


/* =====================================================
   4. Date Range Check
   ===================================================== */

SELECT
    MIN(order_purchase_timestamp) AS first_order_date,
    MAX(order_purchase_timestamp) AS last_order_date
FROM stg_orders;


/* =====================================================
   5. Relationship / Key Matching Checks
   ===================================================== */

-- Orders without matching customer
SELECT 
    COUNT(*) AS orders_without_customer
FROM stg_orders o
LEFT JOIN stg_customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Order items without matching order
SELECT 
    COUNT(*) AS order_items_without_order
FROM stg_order_items oi
LEFT JOIN stg_orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Order items without matching product
SELECT 
    COUNT(*) AS order_items_without_product
FROM stg_order_items oi
LEFT JOIN stg_products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Order items without matching seller
SELECT 
    COUNT(*) AS order_items_without_seller
FROM stg_order_items oi
LEFT JOIN stg_sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL;

-- Payments without matching order
SELECT 
    COUNT(*) AS payments_without_order
FROM stg_order_payments pay
LEFT JOIN stg_orders o
    ON pay.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Reviews without matching order
SELECT 
    COUNT(*) AS reviews_without_order
FROM stg_order_reviews r
LEFT JOIN stg_orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Product categories without English translation
SELECT 
    COUNT(*) AS categories_without_translation
FROM stg_products p
LEFT JOIN stg_product_category_translation t
    ON p.product_category_name = t.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND t.product_category_name IS NULL;