SELECT
    p.product_id,
    p.product_name,

    SUM(
        (p.product_retail_price - p.product_cost)
        * t.quantity
    ) AS total_profit,

    ROUND(
        (
            SUM(
                (p.product_retail_price - p.product_cost)
                * t.quantity
            )
            / NULLIF(
                SUM(p.product_retail_price * t.quantity), 0
            )
        ) * 100,
        2
    ) AS profit_margin,

    CASE
        WHEN
            SUM((p.product_retail_price - p.product_cost) * t.quantity)
            / NULLIF(SUM(p.product_retail_price * t.quantity), 0) >= 0.30
            THEN 'High Margin'

        WHEN
            SUM((p.product_retail_price - p.product_cost) * t.quantity)
            / NULLIF(SUM(p.product_retail_price * t.quantity), 0) >= 0.15
            THEN 'Medium Margin'

        ELSE 'Low Margin'
    END AS profitability_category

FROM public.mavenmarket_transactions t
JOIN public.mavenmarket_products p
    ON t.product_id = p.product_id

GROUP BY
    p.product_id,
    p.product_name

ORDER BY
    total_profit DESC;