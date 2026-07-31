USE Olist_Ecommerce_Analytics;
GO

/* =====================================================
   04. Create Clean Dimension Tables
   Purpose:
   Create clean dimension tables from staging tables
   for Power BI reporting and analytics.
   ===================================================== */


/* =====================================================
   1. Customer Dimension
   ===================================================== */

DROP TABLE IF EXISTS dbo.dim_customers;
GO

SELECT
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,

    UPPER(LTRIM(RTRIM(customer_city))) AS customer_city,
    UPPER(LTRIM(RTRIM(customer_state))) AS customer_state

INTO dbo.dim_customers
FROM dbo.stg_customers;
GO


/* =====================================================
   2. Seller Dimension
   ===================================================== */

DROP TABLE IF EXISTS dbo.dim_sellers;
GO

SELECT
    seller_id,
    seller_zip_code_prefix,

    UPPER(LTRIM(RTRIM(seller_city))) AS seller_city,
    UPPER(LTRIM(RTRIM(seller_state))) AS seller_state

INTO dbo.dim_sellers
FROM dbo.stg_sellers;
GO


/* =====================================================
   3. Product Dimension
   ===================================================== */

DROP TABLE IF EXISTS dbo.dim_products;
GO

SELECT
    p.product_id,

    COALESCE(
        NULLIF(LTRIM(RTRIM(p.product_category_name)), ''),
        'Unknown'
    ) AS product_category_name_original,

    COALESCE(
        NULLIF(LTRIM(RTRIM(t.product_category_name_english)), ''),
        'Unknown'
    ) AS product_category_name_english,

    p.product_name_lenght,
    p.product_description_lenght,
    p.product_photos_qty,

    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm,

    CASE 
        WHEN p.product_length_cm IS NOT NULL
         AND p.product_height_cm IS NOT NULL
         AND p.product_width_cm IS NOT NULL
        THEN 
            CAST(p.product_length_cm AS FLOAT)
            * CAST(p.product_height_cm AS FLOAT)
            * CAST(p.product_width_cm AS FLOAT)
        ELSE NULL
    END AS product_volume_cm3

INTO dbo.dim_products
FROM dbo.stg_products p
LEFT JOIN dbo.stg_product_category_translation t
    ON p.product_category_name = t.product_category_name;
GO


/* =====================================================
   4. Dimension Table Row Count Validation
   ===================================================== */

SELECT 
    'dim_customers' AS table_name,
    COUNT(*) AS total_rows
FROM dbo.dim_customers

UNION ALL

SELECT 
    'dim_sellers' AS table_name,
    COUNT(*) AS total_rows
FROM dbo.dim_sellers

UNION ALL

SELECT 
    'dim_products' AS table_name,
    COUNT(*) AS total_rows
FROM dbo.dim_products;
GO


/* =====================================================
   5. Product Category Validation
   ===================================================== */

SELECT
    product_category_name_english,
    COUNT(*) AS total_products
FROM dbo.dim_products
GROUP BY product_category_name_english
ORDER BY total_products DESC;
GO