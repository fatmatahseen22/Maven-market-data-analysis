
	SELECT
    DATE_TRUNC('month', t.transaction_date) AS sales_month,
    SUM(t.quantity * p.product_retail_price) AS total_sales
FROM public.mavenmarket_transactions t
JOIN public.mavenmarket_products p
    ON t.product_id = p.product_id
GROUP BY
    DATE_TRUNC('month', t.transaction_date)
ORDER BY
    sales_month desc
	limit 10;