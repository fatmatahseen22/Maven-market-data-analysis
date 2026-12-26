SELECT
    s.store_name,
    SUM(t.quantity * p.product_retail_price) AS total_sales
FROM public.mavenmarket_transactions t
JOIN public.mavenmarket_products p
    ON t.product_id = p.product_id
JOIN public.mavenmarket_stores s
    ON t.store_id = s.store_id
GROUP BY
    s.store_name
ORDER BY
    total_sales DESC;