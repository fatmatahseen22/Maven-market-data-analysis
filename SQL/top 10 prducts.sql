SELECT
    p.product_id,
    p.product_name,
    SUM(t.quantity) AS total_quantity
FROM public.mavenmarket_transactions t
JOIN public.mavenmarket_products p
    ON t.product_id = p.product_id
GROUP BY
    p.product_id,
    p.product_name
ORDER BY total_quantity DESC
limit 10;