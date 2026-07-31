USE Olist_Ecommerce_Analytics;
GO

/* =====================================================
   05. Create Clean Fact Tables
   Purpose:
   Create clean fact tables from staging tables
   for sales, orders, payments, reviews and delivery analysis.
   ===================================================== */


/* =====================================================
   1. Orders Fact Table
   ===================================================== */

DROP TABLE IF EXISTS dbo.fact_orders;
GO

SELECT
    order_id,
    customer_id,

    LOWER(LTRIM(RTRIM(order_status))) AS order_status,

    order_purchase_timestamp,
    order_approved_at,
    order_delivered_carrier_date,
    order_delivered_customer_date,
    order_estimated_delivery_date,

    CAST(order_purchase_timestamp AS DATE) AS order_purchase_date,
    CAST(order_approved_at AS DATE) AS order_approved_date,
    CAST(order_delivered_carrier_date AS DATE) AS order_delivered_carrier_date_only,
    CAST(order_delivered_customer_date AS DATE) AS order_delivered_customer_date_only,
    CAST(order_estimated_delivery_date AS DATE) AS order_estimated_delivery_date_only,

    DATEDIFF(DAY, order_purchase_timestamp, order_approved_at) AS approval_days,

    DATEDIFF(DAY, order_purchase_timestamp, order_delivered_customer_date) AS delivery_days,

    DATEDIFF(DAY, order_purchase_timestamp, order_estimated_delivery_date) AS estimated_delivery_days,

    DATEDIFF(DAY, order_estimated_delivery_date, order_delivered_customer_date) AS delivery_delay_days,

    CASE 
        WHEN LOWER(LTRIM(RTRIM(order_status))) = 'delivered' THEN 1
        ELSE 0
    END AS is_delivered,

    CASE 
        WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1
        ELSE 0
    END AS is_late_delivery

INTO dbo.fact_orders
FROM dbo.stg_orders;
GO


/* =====================================================
   2. Order Items Fact Table
   ===================================================== */

DROP TABLE IF EXISTS dbo.fact_order_items;
GO

SELECT
    CONCAT(order_id, '-', order_item_id) AS order_item_key,

    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date,

    CAST(shipping_limit_date AS DATE) AS shipping_limit_date_only,

    price,
    freight_value,

    price + freight_value AS total_item_value

INTO dbo.fact_order_items
FROM dbo.stg_order_items;
GO


/* =====================================================
   3. Payments Fact Table
   ===================================================== */

DROP TABLE IF EXISTS dbo.fact_payments;
GO

SELECT
    CONCAT(order_id, '-', payment_sequential) AS payment_key,

    order_id,
    payment_sequential,

    LOWER(LTRIM(RTRIM(payment_type))) AS payment_type,

    payment_installments,
    payment_value

INTO dbo.fact_payments
FROM dbo.stg_order_payments;
GO


/* =====================================================
   4. Reviews Fact Table
   ===================================================== */

DROP TABLE IF EXISTS dbo.fact_reviews;
GO

SELECT
    review_id,
    order_id,
    review_score,

    review_creation_date,
    review_answer_timestamp,

    CAST(review_creation_date AS DATE) AS review_creation_date_only,
    CAST(review_answer_timestamp AS DATE) AS review_answer_date_only,

    DATEDIFF(DAY, review_creation_date, review_answer_timestamp) AS review_response_days,

    CASE 
        WHEN NULLIF(LTRIM(RTRIM(review_comment_title)), '') IS NOT NULL THEN 1
        ELSE 0
    END AS has_review_title,

    CASE 
        WHEN NULLIF(LTRIM(RTRIM(review_comment_message)), '') IS NOT NULL THEN 1
        ELSE 0
    END AS has_review_message

INTO dbo.fact_reviews
FROM dbo.stg_order_reviews;
GO


/* =====================================================
   5. Fact Table Row Count Validation
   ===================================================== */

SELECT 
    'fact_orders' AS table_name,
    COUNT(*) AS total_rows
FROM dbo.fact_orders

UNION ALL

SELECT 
    'fact_order_items' AS table_name,
    COUNT(*) AS total_rows
FROM dbo.fact_order_items

UNION ALL

SELECT 
    'fact_payments' AS table_name,
    COUNT(*) AS total_rows
FROM dbo.fact_payments

UNION ALL

SELECT 
    'fact_reviews' AS table_name,
    COUNT(*) AS total_rows
FROM dbo.fact_reviews;
GO


/* =====================================================
   6. Basic Sales Validation
   ===================================================== */

SELECT
    COUNT(DISTINCT order_id) AS total_orders_in_items,
    COUNT(*) AS total_order_items,
    SUM(price) AS total_product_sales,
    SUM(freight_value) AS total_freight_value,
    SUM(total_item_value) AS total_item_value
FROM dbo.fact_order_items;
GO


/* =====================================================
   7. Payment Type Validation
   ===================================================== */

SELECT
    payment_type,
    COUNT(*) AS total_payments,
    SUM(payment_value) AS total_payment_value
FROM dbo.fact_payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;
GO


/* =====================================================
   8. Review Score Validation
   ===================================================== */

SELECT
    review_score,
    COUNT(*) AS total_reviews
FROM dbo.fact_reviews
GROUP BY review_score
ORDER BY review_score;
GO


/* =====================================================
   9. Order Status Validation
   ===================================================== */

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM dbo.fact_orders
GROUP BY order_status
ORDER BY total_orders DESC;
GO
