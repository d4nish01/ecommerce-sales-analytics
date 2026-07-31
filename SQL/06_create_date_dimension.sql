USE Olist_Ecommerce_Analytics;
GO

/* =====================================================
   06. Create Date Dimension
   Purpose:
   Create a clean date dimension table for Power BI
   time-based analysis and date filtering.
   ===================================================== */


DROP TABLE IF EXISTS dbo.dim_date;
GO


/* =====================================================
   1. Find Minimum and Maximum Dates from Fact Tables
   ===================================================== */

DECLARE @StartDate DATE;
DECLARE @EndDate DATE;

WITH all_dates AS
(
    SELECT order_purchase_date AS date_value
    FROM dbo.fact_orders
    WHERE order_purchase_date IS NOT NULL

    UNION ALL

    SELECT order_approved_date
    FROM dbo.fact_orders
    WHERE order_approved_date IS NOT NULL

    UNION ALL

    SELECT order_delivered_carrier_date_only
    FROM dbo.fact_orders
    WHERE order_delivered_carrier_date_only IS NOT NULL

    UNION ALL

    SELECT order_delivered_customer_date_only
    FROM dbo.fact_orders
    WHERE order_delivered_customer_date_only IS NOT NULL

    UNION ALL

    SELECT order_estimated_delivery_date_only
    FROM dbo.fact_orders
    WHERE order_estimated_delivery_date_only IS NOT NULL

    UNION ALL

    SELECT shipping_limit_date_only
    FROM dbo.fact_order_items
    WHERE shipping_limit_date_only IS NOT NULL

    UNION ALL

    SELECT review_creation_date_only
    FROM dbo.fact_reviews
    WHERE review_creation_date_only IS NOT NULL

    UNION ALL

    SELECT review_answer_date_only
    FROM dbo.fact_reviews
    WHERE review_answer_date_only IS NOT NULL
)
SELECT
    @StartDate = MIN(date_value),
    @EndDate = MAX(date_value)
FROM all_dates;


/* =====================================================
   2. Generate Date Dimension
   ===================================================== */

WITH date_series AS
(
    SELECT @StartDate AS full_date

    UNION ALL

    SELECT DATEADD(DAY, 1, full_date)
    FROM date_series
    WHERE full_date < @EndDate
)
SELECT
    YEAR(full_date) * 10000 
        + MONTH(full_date) * 100 
        + DAY(full_date) AS date_key,

    full_date,

    YEAR(full_date) AS year,
    DATEPART(QUARTER, full_date) AS quarter,
    CONCAT('Q', DATEPART(QUARTER, full_date)) AS quarter_name,

    MONTH(full_date) AS month_number,
    DATENAME(MONTH, full_date) AS month_name,

    CONCAT(
        YEAR(full_date), 
        '-', 
        RIGHT('0' + CAST(MONTH(full_date) AS VARCHAR(2)), 2)
    ) AS year_month,

    DAY(full_date) AS day_of_month,
    DATENAME(WEEKDAY, full_date) AS day_name,

    ((DATEPART(WEEKDAY, full_date) + @@DATEFIRST - 2) % 7) + 1 AS day_of_week_number,

    DATEPART(ISO_WEEK, full_date) AS week_of_year,

    CASE 
        WHEN (((DATEPART(WEEKDAY, full_date) + @@DATEFIRST - 2) % 7) + 1) IN (6, 7)
        THEN 1
        ELSE 0
    END AS is_weekend,

    DATEFROMPARTS(YEAR(full_date), MONTH(full_date), 1) AS month_start_date,

    EOMONTH(full_date) AS month_end_date

INTO dbo.dim_date
FROM date_series
OPTION (MAXRECURSION 0);
GO


/* =====================================================
   3. Add Primary Key
   ===================================================== */

ALTER TABLE dbo.dim_date
ALTER COLUMN date_key INT NOT NULL;
GO

ALTER TABLE dbo.dim_date
ADD CONSTRAINT PK_dim_date PRIMARY KEY (date_key);
GO


/* =====================================================
   4. Date Dimension Validation
   ===================================================== */

SELECT
    MIN(full_date) AS first_date,
    MAX(full_date) AS last_date,
    COUNT(*) AS total_dates
FROM dbo.dim_date;
GO


/* =====================================================
   5. Sample Date Dimension Data
   ===================================================== */

SELECT TOP 10 *
FROM dbo.dim_date
ORDER BY full_date;
GO