WITH sales AS (
    SELECT
        product_id,
        SUM(quantity) AS total_sold
    FROM public.mavenmarket_transactions
    GROUP BY product_id
),

returns AS (
    SELECT
        product_id,
        SUM(quantity) AS total_returned
    FROM public.mavenmarket_returns
    GROUP BY product_id
),

product_metrics AS (
    SELECT
        p.product_id,
        p.product_name,
        COALESCE(s.total_sold, 0) AS total_sold,
        COALESCE(r.total_returned, 0) AS total_returned,

        ROUND(
            COALESCE(r.total_returned, 0)::numeric
            * 100 / NULLIF(s.total_sold, 0),
            2
        ) AS return_rate

    FROM public.mavenmarket_products p
    LEFT JOIN sales s
        ON p.product_id = s.product_id
    LEFT JOIN returns r
        ON p.product_id = r.product_id
)

SELECT
    product_id,
    product_name,
    total_sold,
    total_returned,
    return_rate,

    RANK() OVER (
        ORDER BY total_returned DESC
    ) AS return_rank,

    CASE
        WHEN total_sold = 0 THEN 'No Sales'
        WHEN return_rate >= 10 THEN 'High Return Rate'
        WHEN return_rate >= 5 THEN 'Medium Return Rate'
        ELSE 'Low Return Rate'
    END AS return_category

FROM product_metrics
ORDER BY return_rank, return_rate DESC NULLS LAST;