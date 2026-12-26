SELECT
    c.customer_id,
    c.first_name,
    c.last_name,
    COUNT(*) AS total_purchases
FROM public.mavenmarket_transactions t
JOIN public.mavenmarket_customers c
    ON t.customer_id = c.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
HAVING
    COUNT(*) > 150
ORDER BY
    total_purchases DESC
	limit 10;
	