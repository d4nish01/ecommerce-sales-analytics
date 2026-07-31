USE Olist_Ecommerce_Analytics;
GO

/* =====================================================
   07. Relationship Validation
   Purpose:
   Validate relationships between clean fact and dimension
   tables before connecting the model to Power BI.
   ===================================================== */


/* =====================================================
   1. Duplicate Key Checks in Clean Dimension Tables
   ===================================================== */

SELECT 
    'dim_customers duplicate customer_id' AS check_name,
    COUNT(*) AS issue_count
FROM
(
    SELECT customer_id
    FROM dbo.dim_customers
    GROUP BY customer_id
    HAVING COUNT(*) > 1
) x

UNION ALL

SELECT 
    'dim_sellers duplicate seller_id' AS check_name,
    COUNT(*) AS issue_count
FROM
(
    SELECT seller_id
    FROM dbo.dim_sellers
    GROUP BY seller_id
    HAVING COUNT(*) > 1
) x

UNION ALL

SELECT 
    'dim_products duplicate product_id' AS check_name,
    COUNT(*) AS issue_count
FROM
(
    SELECT product_id
    FROM dbo.dim_products
    GROUP BY product_id
    HAVING COUNT(*) > 1
) x

UNION ALL

SELECT 
    'fact_orders duplicate order_id' AS check_name,
    COUNT(*) AS issue_count
FROM
(
    SELECT order_id
    FROM dbo.fact_orders
    GROUP BY order_id
    HAVING COUNT(*) > 1
) x

UNION ALL

SELECT 
    'fact_order_items duplicate order_item_key' AS check_name,
    COUNT(*) AS issue_count
FROM
(
    SELECT order_item_key
    FROM dbo.fact_order_items
    GROUP BY order_item_key
    HAVING COUNT(*) > 1
) x

UNION ALL

SELECT 
    'fact_payments duplicate payment_key' AS check_name,
    COUNT(*) AS issue_count
FROM
(
    SELECT payment_key
    FROM dbo.fact_payments
    GROUP BY payment_key
    HAVING COUNT(*) > 1
) x;
GO


/* =====================================================
   2. Relationship Matching Checks
   ===================================================== */

SELECT 
    'fact_orders without matching customer' AS check_name,
    COUNT(*) AS issue_count
FROM dbo.fact_orders o
LEFT JOIN dbo.dim_customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT 
    'fact_order_items without matching order' AS check_name,
    COUNT(*) AS issue_count
FROM dbo.fact_order_items oi
LEFT JOIN dbo.fact_orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT 
    'fact_order_items without matching product' AS check_name,
    COUNT(*) AS issue_count
FROM dbo.fact_order_items oi
LEFT JOIN dbo.dim_products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT 
    'fact_order_items without matching seller' AS check_name,
    COUNT(*) AS issue_count
FROM dbo.fact_order_items oi
LEFT JOIN dbo.dim_sellers s
    ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL

UNION ALL

SELECT 
    'fact_payments without matching order' AS check_name,
    COUNT(*) AS issue_count
FROM dbo.fact_payments pay
LEFT JOIN dbo.fact_orders o
    ON pay.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT 
    'fact_reviews without matching order' AS check_name,
    COUNT(*) AS issue_count
FROM dbo.fact_reviews r
LEFT JOIN dbo.fact_orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;
GO


/* =====================================================
   3. Date Dimension Relationship Checks
   ===================================================== */

SELECT 
    'fact_orders purchase date without dim_date' AS check_name,
    COUNT(*) AS issue_count
FROM dbo.fact_orders o
LEFT JOIN dbo.dim_date d
    ON o.order_purchase_date = d.full_date
WHERE o.order_purchase_date IS NOT NULL
  AND d.full_date IS NULL

UNION ALL

SELECT 
    'fact_orders approved date without dim_date' AS check_name,
    COUNT(*) AS issue_count
FROM dbo.fact_orders o
LEFT JOIN dbo.dim_date d
    ON o.order_approved_date = d.full_date
WHERE o.order_approved_date IS NOT NULL
  AND d.full_date IS NULL

UNION ALL

SELECT 
    'fact_orders delivered customer date without dim_date' AS check_name,
    COUNT(*) AS issue_count
FROM dbo.fact_orders o
LEFT JOIN dbo.dim_date d
    ON o.order_delivered_customer_date_only = d.full_date
WHERE o.order_delivered_customer_date_only IS NOT NULL
  AND d.full_date IS NULL

UNION ALL

SELECT 
    'fact_order_items shipping limit date without dim_date' AS check_name,
    COUNT(*) AS issue_count
FROM dbo.fact_order_items oi
LEFT JOIN dbo.dim_date d
    ON oi.shipping_limit_date_only = d.full_date
WHERE oi.shipping_limit_date_only IS NOT NULL
  AND d.full_date IS NULL

UNION ALL

SELECT 
    'fact_reviews creation date without dim_date' AS check_name,
    COUNT(*) AS issue_count
FROM dbo.fact_reviews r
LEFT JOIN dbo.dim_date d
    ON r.review_creation_date_only = d.full_date
WHERE r.review_creation_date_only IS NOT NULL
  AND d.full_date IS NULL

UNION ALL

SELECT 
    'fact_reviews answer date without dim_date' AS check_name,
    COUNT(*) AS issue_count
FROM dbo.fact_reviews r
LEFT JOIN dbo.dim_date d
    ON r.review_answer_date_only = d.full_date
WHERE r.review_answer_date_only IS NOT NULL
  AND d.full_date IS NULL;
GO


/* =====================================================
   4. Final Model Table Summary
   ===================================================== */

SELECT 'dim_customers' AS table_name, COUNT(*) AS total_rows FROM dbo.dim_customers
UNION ALL
SELECT 'dim_sellers', COUNT(*) FROM dbo.dim_sellers
UNION ALL
SELECT 'dim_products', COUNT(*) FROM dbo.dim_products
UNION ALL
SELECT 'dim_date', COUNT(*) FROM dbo.dim_date
UNION ALL
SELECT 'fact_orders', COUNT(*) FROM dbo.fact_orders
UNION ALL
SELECT 'fact_order_items', COUNT(*) FROM dbo.fact_order_items
UNION ALL
SELECT 'fact_payments', COUNT(*) FROM dbo.fact_payments
UNION ALL
SELECT 'fact_reviews', COUNT(*) FROM dbo.fact_reviews;
GO