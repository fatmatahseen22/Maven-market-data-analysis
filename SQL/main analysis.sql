CREATE TABLE MAVENMARKET_CUSTOMERS (customer_id INTEGER PRIMARY KEY,
    customer_acct_num BIGINT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    customer_address VARCHAR(150),
    customer_city VARCHAR(100),
    customer_state_province VARCHAR(50),
    customer_postal_code VARCHAR(20),
    customer_country VARCHAR(50),
    birthdate DATE,
    marital_status VARCHAR(10),
    yearly_income VARCHAR(30),
    gender VARCHAR(10),
    total_children INTEGER,
    num_children_at_home INTEGER,
    education VARCHAR(50),
    acct_open_date DATE,
    member_card VARCHAR(20),
    occupation VARCHAR(50),
    homeowner VARCHAR(5)
);
select count(*)
from public.mavenmarket_customers
select*
from public.mavenmarket_customers
limit10;
  
  CREATE TABLE mavenmarket_products (
    product_id INTEGER PRIMARY KEY,
    product_brand VARCHAR(100),
    product_name VARCHAR(150),
    product_sku BIGINT,
    product_retail_price NUMERIC(10,2),
    product_cost NUMERIC(10,2),
    product_weight NUMERIC(10,2),
    recyclable BOOLEAN,
    low_fat BOOLEAN
);
select*
from public.mavenmarket_products
limit 10;

CREATE TABLE mavenmarket_regions (
    region_id INTEGER PRIMARY KEY,
    sales_district VARCHAR(100),
    sales_region VARCHAR(100)
);
select*
from public.mavenmarket_regions
limit 10;

CREATE TABLE mavenmarket_stores (
    store_id INTEGER PRIMARY KEY,
    region_id INTEGER,
    store_type VARCHAR(100),
    store_name VARCHAR(100),
    store_street_address VARCHAR(150),
    store_city VARCHAR(100),
    store_state VARCHAR(50),
    store_country VARCHAR(50),
    store_phone VARCHAR(30),
    first_opened_date DATE,
    last_remodel_date DATE,
    total_sqft INTEGER,
    grocery_sqft INTEGER
);
	
select *
from public.mavenmarket_stores
limit 10;

CREATE TABLE mavenmarket_calendar (
    date DATE PRIMARY KEY
);
select *
from public.mavenmarket_calendar
limit 10;

CREATE TABLE mavenmarket_transactions (
    transaction_date DATE,
    stock_date DATE,
    product_id INTEGER,
    customer_id INTEGER,
    store_id INTEGER,
    quantity INTEGER
);

select *
from public.mavenmarket_transactions
limit 10;

CREATE TABLE mavenmarket_returns (
    return_date DATE,
    product_id INTEGER,
    store_id INTEGER,
    quantity INTEGER
);
select *
from public.mavenmarket_returns
limit 10;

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

SELECT
    EXTRACT(YEAR FROM d.date) AS sales_year,
    SUM(t.quantity * p.product_retail_price) AS total_sales
FROM public.mavenmarket_transactions t
JOIN public.mavenmarket_products p
    ON t.product_id = p.product_id
JOIN public.mavenmarket_calendar d
    ON t.transaction_date = d.date
GROUP BY
    EXTRACT(YEAR FROM d.date)
ORDER BY sales_year;

SELECT
    r.sales_region,
    SUM(t.quantity * p.product_retail_price) AS total_sales
FROM public.mavenmarket_transactions t
JOIN public.mavenmarket_products p
    ON t.product_id = p.product_id
JOIN public.mavenmarket_stores s
    ON t.store_id = s.store_id
JOIN public.mavenmarket_regions r
    ON s.region_id = r.region_id
GROUP BY
    r.sales_region
ORDER BY
    total_sales DESC;
	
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
    total_purchases DESC;
	
	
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
	
	
	wITH sales AS (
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