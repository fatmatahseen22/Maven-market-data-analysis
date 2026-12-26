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