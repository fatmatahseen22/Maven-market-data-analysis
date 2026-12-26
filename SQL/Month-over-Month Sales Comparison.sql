WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', t.transaction_date) AS sales_month,
        SUM(t.quantity * p.product_retail_price) AS total_sales
    FROM public.mavenmarket_transactions t
    JOIN public.mavenmarket_products p
        ON t.product_id = p.product_id
    GROUP BY
        DATE_TRUNC('month', t.transaction_date)
),

sales_comparison AS (
    SELECT
        sales_month,
        total_sales,
        LAG(total_sales) OVER (
            ORDER BY sales_month
        ) AS previous_month_sales
    FROM monthly_sales
)

SELECT
    sales_month,
    total_sales,
    previous_month_sales,
    total_sales - previous_month_sales AS sales_difference
FROM sales_comparison
ORDER BY sales_month;