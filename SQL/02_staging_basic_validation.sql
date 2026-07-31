USE Olist_Ecommerce_Analytics;
GO

-- Row count check for all staging tables
SELECT 'stg_customers' AS table_name, COUNT(*) AS total_rows FROM dbo.stg_customers
UNION ALL
SELECT 'stg_geolocation', COUNT(*) FROM dbo.stg_geolocation
UNION ALL
SELECT 'stg_orders', COUNT(*) FROM dbo.stg_orders
UNION ALL
SELECT 'stg_order_items', COUNT(*) FROM dbo.stg_order_items
UNION ALL
SELECT 'stg_order_payments', COUNT(*) FROM dbo.stg_order_payments
UNION ALL
SELECT 'stg_order_reviews', COUNT(*) FROM dbo.stg_order_reviews
UNION ALL
SELECT 'stg_products', COUNT(*) FROM dbo.stg_products
UNION ALL
SELECT 'stg_sellers', COUNT(*) FROM dbo.stg_sellers
UNION ALL
SELECT 'stg_product_category_translation', COUNT(*) FROM dbo.stg_product_category_translation;
GO

-- Column check for all staging tables
SELECT
    TABLE_NAME AS table_name,
    COLUMN_NAME AS column_name,
    DATA_TYPE AS data_type,
    CHARACTER_MAXIMUM_LENGTH AS character_maximum_length,
    IS_NULLABLE AS is_nullable
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME IN (
        'stg_customers',
        'stg_geolocation',
        'stg_orders',
        'stg_order_items',
        'stg_order_payments',
        'stg_order_reviews',
        'stg_products',
        'stg_sellers',
        'stg_product_category_translation'
  )
ORDER BY TABLE_NAME, ORDINAL_POSITION;
GO
