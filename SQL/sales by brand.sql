SELECT
    p.product_brand,
    SUM(t.quantity * p.product_retail_price) AS total_sales
FROM public.mavenmarket_transactions t
JOIN public.mavenmarket_products p
    ON t.product_id = p.product_id
GROUP BY
    p.product_brand
ORDER BY
    total_sales DESC;