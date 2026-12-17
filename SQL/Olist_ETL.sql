CREATE DATABASE olist_db;

-- =========================================================
-- OLIST BRAZIL E-COMMERCE DATABASE SCHEMA
-- PostgreSQL
-- =========================================================

-- 1. CUSTOMERS
CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INTEGER,
    customer_city VARCHAR(100),
    customer_state VARCHAR(50)
);


-- 2. SELLERS
CREATE TABLE sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix INTEGER,
    seller_city VARCHAR(100),
    seller_state VARCHAR(50)
);

-- 3. PRODUCTS
CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(150),
    product_name_lenght INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty INTEGER,
    product_weight_g NUMERIC(12,2),
    product_length_cm NUMERIC(12,2),
    product_height_cm NUMERIC(12,2),
    product_width_cm NUMERIC(12,2)
);


-- 4. ORDERS
CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) NOT NULL,
    order_status VARCHAR(30),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date DATE,

    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);


-- 5. ORDER ITEMS
CREATE TABLE order_items (
    order_id VARCHAR(50) NOT NULL,
    order_item_id INTEGER NOT NULL,
    product_id VARCHAR(50) NOT NULL,
    seller_id VARCHAR(50) NOT NULL,
    shipping_limit_date TIMESTAMP,
    price NUMERIC(12,2),
    freight_value NUMERIC(12,2),

    PRIMARY KEY (order_id, order_item_id),

    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    CONSTRAINT fk_order_items_product
        FOREIGN KEY (product_id)
        REFERENCES products(product_id),

    CONSTRAINT fk_order_items_seller
        FOREIGN KEY (seller_id)
        REFERENCES sellers(seller_id)
);


-- 6. ORDER PAYMENTS
CREATE TABLE order_payments (
    order_id VARCHAR(50) NOT NULL,
    payment_sequential INTEGER NOT NULL,
    payment_type VARCHAR(30),
    payment_installments INTEGER,
    payment_value NUMERIC(12,2),

    PRIMARY KEY (order_id, payment_sequential),

    CONSTRAINT fk_order_payments_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);


-- 7. ORDER REVIEWS
CREATE TABLE order_reviews (
    review_id VARCHAR(50) NOT NULL,
    order_id VARCHAR(50) NOT NULL,
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP,

    PRIMARY KEY (review_id, order_id),

    CONSTRAINT fk_order_reviews_order
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
);


-- 8. GEOLOCATION
CREATE TABLE geolocation (
    geolocation_zip_code_prefix INTEGER,
    geolocation_lat NUMERIC(12,8),
    geolocation_lng NUMERIC(12,8),
    geolocation_city VARCHAR(100),
    geolocation_state CHAR(2)
);


-- 9. PRODUCT CATEGORY TRANSLATION
CREATE TABLE product_category_translation (
    product_category_name VARCHAR(150) PRIMARY KEY,
    product_category_name_english VARCHAR(150)
);


-- =========================================================
-- CUSTOMER TABLE CLEANING
-- PostgreSQL / pgAdmin
-- =========================================================

-- Check the customer table
SELECT *
FROM geolocation;

-- Check NULL values
SELECT
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS null_customer_id,
    COUNT(*) FILTER (WHERE customer_unique_id IS NULL) AS null_unique_id,
    COUNT(*) FILTER (WHERE customer_city IS NULL) AS null_city,
    COUNT(*) FILTER (WHERE customer_state IS NULL) AS null_state
FROM customers;

-- Check duplicate customer IDs
SELECT
    customer_id,
    COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Clean city
UPDATE customers
SET customer_city = INITCAP(LOWER(TRIM(customer_city)));

-- Convert state abbreviations to full names
UPDATE customers
SET customer_state =
CASE customer_state
    WHEN 'AC' THEN 'Acre'
    WHEN 'AL' THEN 'Alagoas'
    WHEN 'AP' THEN 'Amapa'
    WHEN 'AM' THEN 'Amazonas'
    WHEN 'BA' THEN 'Bahia'
    WHEN 'CE' THEN 'Ceara'
    WHEN 'DF' THEN 'Distrito Federal'
    WHEN 'ES' THEN 'Espirito Santo'
    WHEN 'GO' THEN 'Goias'
    WHEN 'MA' THEN 'Maranhao'
    WHEN 'MT' THEN 'Mato Grosso'
    WHEN 'MS' THEN 'Mato Grosso do Sul'
    WHEN 'MG' THEN 'Minas Gerais'
    WHEN 'PA' THEN 'Para'
    WHEN 'PB' THEN 'Paraiba'
    WHEN 'PR' THEN 'Parana'
    WHEN 'PE' THEN 'Pernambuco'
    WHEN 'PI' THEN 'Piaui'
    WHEN 'RJ' THEN 'Rio de Janeiro'
    WHEN 'RN' THEN 'Rio Grande do Norte'
    WHEN 'RS' THEN 'Rio Grande do Sul'
    WHEN 'RO' THEN 'Rondonia'
    WHEN 'RR' THEN 'Roraima'
    WHEN 'SC' THEN 'Santa Catarina'
    WHEN 'SP' THEN 'Sao Paulo'
    WHEN 'SE' THEN 'Sergipe'
    WHEN 'TO' THEN 'Tocantins'
    ELSE customer_state
END;

-- Check final cleaned data
SELECT *
FROM customers
LIMIT 20;

-- Check unique customer city and state combinations
SELECT DISTINCT
    customer_city,
    customer_state
FROM customers
ORDER BY customer_state, customer_city;

-- Check the current state abbreviations
SELECT
    customer_state,
    COUNT(*) AS customer_count
FROM customers
GROUP BY customer_state
ORDER BY customer_count DESC ;

-- =========================================================
-- SELLERS TABLE CLEANING
-- PostgreSQL / pgAdmin
-- =========================================================


-- 1. View the sellers table
SELECT *
FROM sellers;


-- 2. Check unique seller cities and states
SELECT DISTINCT
    seller_city,
    seller_state
FROM sellers
ORDER BY seller_state, seller_city;


-- 3. Check seller state abbreviations
SELECT
    seller_state,
    COUNT(*) AS seller_count
FROM sellers
GROUP BY seller_state
ORDER BY seller_state;


-- 4. Clean seller city
-- TRIM    = removes unnecessary spaces
-- LOWER   = converts text to lowercase
-- INITCAP = converts words to proper case

UPDATE sellers
SET seller_city = INITCAP(LOWER(TRIM(seller_city)));

-- 5. Convert seller state abbreviations
-- into full state names

UPDATE sellers
SET seller_state =
CASE seller_state
    WHEN 'AC' THEN 'Acre'
    WHEN 'AL' THEN 'Alagoas'
    WHEN 'AP' THEN 'Amapa'
    WHEN 'AM' THEN 'Amazonas'
    WHEN 'BA' THEN 'Bahia'
    WHEN 'CE' THEN 'Ceara'
    WHEN 'DF' THEN 'Distrito Federal'
    WHEN 'ES' THEN 'Espirito Santo'
    WHEN 'GO' THEN 'Goias'
    WHEN 'MA' THEN 'Maranhao'
    WHEN 'MT' THEN 'Mato Grosso'
    WHEN 'MS' THEN 'Mato Grosso do Sul'
    WHEN 'MG' THEN 'Minas Gerais'
    WHEN 'PA' THEN 'Para'
    WHEN 'PB' THEN 'Paraiba'
    WHEN 'PR' THEN 'Parana'
    WHEN 'PE' THEN 'Pernambuco'
    WHEN 'PI' THEN 'Piaui'
    WHEN 'RJ' THEN 'Rio de Janeiro'
    WHEN 'RN' THEN 'Rio Grande do Norte'
    WHEN 'RS' THEN 'Rio Grande do Sul'
    WHEN 'RO' THEN 'Rondonia'
    WHEN 'RR' THEN 'Roraima'
    WHEN 'SC' THEN 'Santa Catarina'
    WHEN 'SP' THEN 'Sao Paulo'
    WHEN 'SE' THEN 'Sergipe'
    WHEN 'TO' THEN 'Tocantins'
    ELSE seller_state
END;


-- 6. Check the cleaned seller data
SELECT *
FROM sellers;


-- 7. Check final city and state values
SELECT DISTINCT
    seller_city,
    seller_state
FROM olist_sellers_dataset
ORDER BY seller_state, seller_city;


-- 8. Check how many sellers are in each state
SELECT
    seller_state,
    COUNT(*) AS seller_count
FROM olist_sellers_dataset
GROUP BY seller_state
ORDER BY seller_count DESC;

-- =========================================================
-- PRODUCT TABLE CLEANING
-- PostgreSQL / pgAdmin
-- =========================================================


-- 1. View product table
SELECT *
FROM products;


-- =========================================================
-- 2. CHECK DUPLICATE PRODUCT IDs
-- =========================================================

SELECT
    product_id,
    COUNT(*) AS duplicate_count
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- =========================================================
-- 3. CHECK TOTAL PRODUCTS AND UNIQUE PRODUCTS
-- =========================================================

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT product_id) AS unique_product_ids
FROM products;


-- =========================================================
-- 4. CHECK NULL PRODUCT IDs
-- =========================================================

SELECT COUNT(*) AS null_product_ids
FROM products
WHERE product_id IS NULL;


-- =========================================================
-- 5. CHECK PRODUCT CATEGORY VALUES
-- =========================================================

SELECT DISTINCT
    product_category_name
FROM products
ORDER BY product_category_name;


-- =========================================================
-- 6. CHECK CATEGORY VALUES WITH THEIR COUNTS
-- =========================================================

SELECT
    product_category_name,
    COUNT(*) AS product_count
FROM products
GROUP BY product_category_name
ORDER BY product_category_name;


-- =========================================================
-- 7. CLEAN PRODUCT CATEGORY NAME
-- =========================================================
-- TRIM    = removes extra spaces
-- LOWER   = standardizes the text
-- INITCAP = first letter of each word becomes uppercase
--
-- Example:
-- beleza_saude → Beleza_Saude
-- informatica → Informatica
--
-- Accented characters such as ã, ç, á are preserved.

UPDATE products
SET product_category_name =
    INITCAP(
        LOWER(
            TRIM(product_category_name)
        )
    )
WHERE product_category_name IS NOT NULL;


-- =========================================================
-- 8. CHECK CLEANED CATEGORY VALUES
-- =========================================================

SELECT DISTINCT
    product_category_name
FROM products
ORDER BY product_category_name;


-- =========================================================
-- 9. CHECK CATEGORY VALUES AFTER CLEANING
-- =========================================================

SELECT
    product_category_name,
    COUNT(*) AS product_count
FROM products
GROUP BY product_category_name
ORDER BY product_count DESC;

-- =========================================================
-- 10. REPLACE PRODUCT_CATEGORY_NAME NULL VALUES WITH UNKNOWN
-- =========================================================

UPDATE products
SET	product_category_name = 'Unknown'
WHERE product_category_name IS NULL;

-- =========================================================
-- 11. FINAL PRODUCT CHECK
-- =========================================================

SELECT *    
FROM products;

-- =========================================================
-- OLIST ORDERS TABLE CLEANING
-- PostgreSQL / pgAdmin
-- =========================================================


-- INSPECT THE ORDERS TABLE

SELECT *
FROM orders
LIMIT 20;

-- CHECK TOTAL NUMBER OF ROWS
-- =========================================================

SELECT COUNT(*) AS total_orders
FROM orders;

-- Check Null values
SELECT 'order_id' AS column_name,
       COUNT(*) AS null_count
FROM orders
WHERE order_id IS NULL

UNION ALL

SELECT 'customer_id',
       COUNT(*)
FROM orders
WHERE customer_id IS NULL

UNION ALL

SELECT 'order_status',
       COUNT(*)
FROM orders
WHERE order_status IS NULL

UNION ALL

SELECT 'order_purchase_timestamp',
       COUNT(*)
FROM orders
WHERE order_purchase_timestamp IS NULL

UNION ALL

SELECT 'order_approved_at',
       COUNT(*)
FROM orders
WHERE order_approved_at IS NULL

UNION ALL

SELECT 'order_delivered_carrier_date',
       COUNT(*)
FROM orders
WHERE order_delivered_carrier_date IS NULL

UNION ALL

SELECT 'order_delivered_customer_date',
       COUNT(*)
FROM orders
WHERE order_delivered_customer_date IS NULL

UNION ALL

SELECT 'order_estimated_delivery_date',
       COUNT(*)
FROM orders
WHERE order_estimated_delivery_date IS NULL;

-- CHECK DUPLICATE ORDER IDs

SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- STANDARDIZE ORDER STATUS 

UPDATE orders
SET order_status =
    LOWER(TRIM(order_status))
WHERE order_status IS NOT NULL;

-- CHECK FOR UNEXPECTED ORDER STATUS VALUES

SELECT DISTINCT
    order_status
FROM orders
WHERE order_status NOT IN (
    'delivered',
    'shipped',
    'canceled',
    'unavailable',
    'invoiced',
    'processing',
    'created',
    'approved'
)
ORDER BY order_status;

-- FINAL INSPECTION

SELECT *
FROM orders
LIMIT 20;

-- OLIST ORDER ITEMS DATA CLEANING


-- VIEW THE ORIGINAL DATA

SELECT *
FROM order_items
LIMIT 20;



-- TOTAL NUMBER OF ROWS

SELECT COUNT(*) AS total_rows
FROM order_items;




-- SHOW ONLY COLUMNS THAT CONTAIN NULL VALUES

SELECT 'order_id' AS column_name, COUNT(*) AS null_count
FROM order_items
WHERE order_id IS NULL

UNION ALL

SELECT 'order_item_id', COUNT(*)
FROM order_items
WHERE order_item_id IS NULL

UNION ALL

SELECT 'product_id', COUNT(*)
FROM order_items
WHERE product_id IS NULL

UNION ALL

SELECT 'seller_id', COUNT(*)
FROM order_items
WHERE seller_id IS NULL

UNION ALL

SELECT 'shipping_limit_date', COUNT(*)
FROM order_items
WHERE shipping_limit_date IS NULL

UNION ALL

SELECT 'price', COUNT(*)
FROM order_items
WHERE price IS NULL

UNION ALL

SELECT 'freight_value', COUNT(*)
FROM order_items
WHERE freight_value IS NULL;


-- 6. CHECK DUPLICATES

SELECT
    order_id,
    order_item_id,
    COUNT(*) AS duplicate_count
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- CHECK TOTAL ROWS VS UNIQUE ORDER ITEMS

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT (order_id, order_item_id)) AS unique_order_items
FROM order_items;


-- CHECK PRICE VALUES

SELECT order_id,price
FROM order_items
WHERE price <= 0;


-- CHECK FREIGHT VALUES

SELECT order_id,freight_value
FROM order_items
WHERE freight_value < 0;


-- CHECK PRICE AND FREIGHT STATISTICS

SELECT
    MIN(price) AS min_price,
    MAX(price) AS max_price,
    ROUND(AVG(price), 2) AS average_price,
    MIN(freight_value) AS min_freight_value,
    MAX(freight_value) AS max_freight_value,
    ROUND(AVG(freight_value), 2) AS average_freight_value
FROM order_items;


-- CHECK SHIPPING DATE VALUES

SELECT
    MIN(shipping_limit_date) AS earliest_shipping_date,
    MAX(shipping_limit_date) AS latest_shipping_date
FROM order_items;

-- FINAL DATA QUALITY SUMMARY

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    COUNT(DISTINCT product_id) AS unique_products,
    COUNT(DISTINCT seller_id) AS unique_sellers,
    COUNT(DISTINCT (order_id, order_item_id)) AS unique_order_items,
    ROUND(MIN(price), 2) AS minimum_price,
    ROUND(MAX(price), 2) AS maximum_price,
    ROUND(AVG(price), 2) AS average_price,
    ROUND(MIN(freight_value), 2) AS minimum_freight,
    ROUND(MAX(freight_value), 2) AS maximum_freight,
    ROUND(AVG(freight_value), 2) AS average_freight
FROM order_items;


-- VIEW FINAL CLEANED DATA

SELECT *
FROM order_items
ORDER BY order_id, order_item_id
LIMIT 10;

-- OLIST ORDER PAYMENTS 


-- VIEW DATA
SELECT *
FROM order_payments
LIMIT 20;

-- CHECK TOTAL ROWS
SELECT COUNT(*) AS total_rows
FROM order_payments;


-- CHECK NULL VALUES
SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS order_id_null,
    COUNT(*) FILTER (WHERE payment_sequential IS NULL) AS payment_sequential_null,
    COUNT(*) FILTER (WHERE payment_type IS NULL) AS payment_type_null,
    COUNT(*) FILTER (WHERE payment_installments IS NULL) AS payment_installments_null,
    COUNT(*) FILTER (WHERE payment_value IS NULL) AS payment_value_null
FROM order_payments;


-- CHECK PAYMENT TYPES
SELECT
    payment_type,
    COUNT(*) AS payment_count
FROM order_payments
GROUP BY payment_type
ORDER BY payment_count DESC;


-- CLEAN PAYMENT TYPE

UPDATE order_payments
SET payment_type = LOWER(TRIM(payment_type))
WHERE payment_type IS NOT NULL;

-- CHECK PAYMENT INSTALLMENTS
SELECT
    MIN(payment_installments) AS minimum_installments,
    MAX(payment_installments) AS maximum_installments
FROM order_payments;


-- CHECK INVALID INSTALLMENT VALUES
SELECT *
FROM order_payments
WHERE payment_installments <= 0;


-- CHECK PAYMENT VALUES
SELECT
    MIN(payment_value) AS minimum_payment,
    MAX(payment_value) AS maximum_payment,
    ROUND(AVG(payment_value), 2) AS average_payment
FROM order_payments;


-- CHECK INVALID PAYMENT VALUES
SELECT *
FROM order_payments
WHERE payment_value <= 0;


-- CHECK DUPLICATES
SELECT
    order_id,
    payment_sequential,
    COUNT(*) AS duplicate_count
FROM order_payments
GROUP BY order_id, payment_sequential
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- CHECK MISSING ORDER IDs
SELECT DISTINCT op.order_id
FROM order_payments op
LEFT JOIN orders o
    ON op.order_id = o.order_id
WHERE o.order_id IS NULL;

-- VIEW FINAL CLEANED DATA
SELECT *
FROM order_payments
ORDER BY order_id, payment_sequential
LIMIT 10;

-- OLIST ORDER REVIEWS 
-- VIEW DATA
SELECT *
FROM order_reviews
LIMIT 20;


-- CHECK TOTAL ROWS
SELECT COUNT(*) AS total_rows
FROM order_reviews;


-- CHECK NULL VALUES
SELECT
    COUNT(*) FILTER (WHERE review_id IS NULL) AS review_id_null,
    COUNT(*) FILTER (WHERE order_id IS NULL) AS order_id_null,
    COUNT(*) FILTER (WHERE review_score IS NULL) AS review_score_null,
    COUNT(*) FILTER (WHERE review_comment_title IS NULL) AS review_comment_title_null,
    COUNT(*) FILTER (WHERE review_comment_message IS NULL) AS review_comment_message_null,
    COUNT(*) FILTER (WHERE review_creation_date IS NULL) AS review_creation_date_null,
    COUNT(*) FILTER (WHERE review_answer_timestamp IS NULL) AS review_answer_timestamp_null
FROM order_reviews;

-- Transform the Null_comments
UPDATE order_reviews
SET review_comment_title = 'No Comment'
WHERE review_comment_title IS NULL;

-- Transform the Null_Reviews
UPDATE order_reviews
SET review_comment_message = 'No Comment'
WHERE review_comment_message IS NULL;

-- CHECK REVIEW SCORES
SELECT
    review_score,
    COUNT(*) AS review_count
FROM order_reviews
GROUP BY review_score
ORDER BY review_score;


-- CHECK INVALID REVIEW SCORES
SELECT *
FROM order_reviews
WHERE review_score < 1
   OR review_score > 5;


-- Remove extra spaces

UPDATE order_reviews
SET review_comment_title = TRIM(review_comment_title)
WHERE review_comment_title IS NOT NULL;


-- CLEAN REVIEW COMMENT MESSAGE

UPDATE order_reviews
SET review_comment_message = TRIM(review_comment_message)
WHERE review_comment_message IS NOT NULL;


-- CHECK DUPLICATE REVIEWS
SELECT
    review_id,
    COUNT(*) AS duplicate_count
FROM order_reviews
GROUP BY review_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- CHECK MISSING ORDER IDs
SELECT DISTINCT r.order_id
FROM order_reviews r
LEFT JOIN orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;


-- CHECK REVIEW DATE VALUES
SELECT
    MIN(review_creation_date) AS earliest_review_date,
    MAX(review_creation_date) AS latest_review_date
FROM order_reviews;


-- CHECK REVIEW ANSWER TIMESTAMP
SELECT
    MIN(review_answer_timestamp) AS earliest_answer,
    MAX(review_answer_timestamp) AS latest_answer
FROM order_reviews;

-- VIEW FINAL CLEANED DATA
SELECT *
FROM order_reviews
ORDER BY review_creation_date
LIMIT 10;


-- DATA CLEANING OF GEOLOCATION TABLE
-- VIEW THE GEOLOCATION DATASET

SELECT *
FROM geolocation;

-- CHECK DISTINCT CITY AND STATE VALUES

SELECT DISTINCT
    geolocation_city AS unique_geo,
    geolocation_state
FROM geolocation
ORDER BY geolocation_state, geolocation_city;

-- CHECK NULL VALUES

SELECT
    COUNT(*) FILTER (WHERE geolocation_zip_code_prefix IS NULL)
        AS zip_code_null,
    COUNT(*) FILTER (WHERE geolocation_lat IS NULL)
        AS latitude_null,
    COUNT(*) FILTER (WHERE geolocation_lng IS NULL)
        AS longitude_null,
    COUNT(*) FILTER (WHERE geolocation_city IS NULL)
        AS city_null,
    COUNT(*) FILTER (WHERE geolocation_state IS NULL)
        AS state_null
FROM geolocation;


-- CHECK CITY NAMES CONTAINING NUMBERS

SELECT DISTINCT
    geolocation_city
FROM geolocation
WHERE geolocation_city ~ '[0-9]'
ORDER BY geolocation_city;


-- REMOVE NUMBERS FROM CITY NAMES

UPDATE geolocation
SET geolocation_city =
    REGEXP_REPLACE(geolocation_city, '[0-9]', '', 'g')
WHERE geolocation_city ~ '[0-9]';


-- REMOVE APOSTROPHES

UPDATE geolocation
SET geolocation_city =
    REPLACE(geolocation_city, '''', '')
WHERE geolocation_city LIKE '%''%';


-- REMOVE LEADING "..."

UPDATE geolocation
SET geolocation_city =
    SUBSTRING(geolocation_city FROM 4)
WHERE LEFT(geolocation_city, 3) = '...';


-- REMOVE LEADING "*"

UPDATE geolocation
SET geolocation_city =
    SUBSTRING(geolocation_city FROM 2)
WHERE LEFT(geolocation_city, 1) = '*';


-- REMOVE LEADING "4o. "

UPDATE geolocation
SET geolocation_city =
    SUBSTRING(geolocation_city FROM 5)
WHERE LEFT(geolocation_city, 4) = '4o. ';


-- KEEP ONLY "RIO DE JANEIRO" WHEN IT APPEARS

UPDATE geolocation
SET geolocation_city =
    SUBSTRING(
        geolocation_city
        FROM 1
        FOR POSITION('rio de janeiro' IN LOWER(geolocation_city))
        + LENGTH('rio de janeiro') - 1
    )
WHERE POSITION('rio de janeiro' IN LOWER(geolocation_city)) > 0;


-- REMOVE TRAILING "z-3"

UPDATE geolocation
SET geolocation_city =
    LEFT(
        geolocation_city,
        LENGTH(geolocation_city) - 3
    )
WHERE LOWER(geolocation_city) LIKE '%z-3';


-- REPLACE URL ENCODING SYMBOLS

UPDATE geolocation
SET geolocation_city =
    REPLACE(
        REPLACE(
            geolocation_city,
            '%26apos%3B',
            ''''
        ),
        '%26',
        '&'
    )
WHERE geolocation_city LIKE '%sao joao do pau d%';


-- FIX "D ALHO"

UPDATE geolocation
SET geolocation_city =
    REPLACE(geolocation_city, 'd alho', 'd''alho')
WHERE LOWER(geolocation_city) LIKE '%d alho%';


-- REMOVE EXTRA SPACES

UPDATE geolocation
SET geolocation_city =
    TRIM(
        REGEXP_REPLACE(
            geolocation_city,
            '\s+',
            ' ',
            'g'
        )
    );


-- CAPITALIZE CITY NAMES

UPDATE geolocation
SET geolocation_city =
    INITCAP(LOWER(TRIM(geolocation_city)))
WHERE geolocation_city IS NOT NULL;


-- STANDARDIZE STATE CODES

UPDATE geolocation
SET geolocation_state =
    UPPER(TRIM(geolocation_state))
WHERE geolocation_state IS NOT NULL;


-- ADD FULL STATE NAME COLUMN
ALTER TABLE geolocation
ADD COLUMN IF NOT EXISTS geolocation_state_name VARCHAR(50);


-- CONVERT STATE CODE TO FULL STATE NAME

UPDATE geolocation
SET geolocation_state_name =
    CASE geolocation_state
        WHEN 'AC' THEN 'Acre'
        WHEN 'AL' THEN 'Alagoas'
        WHEN 'AP' THEN 'Amapá'
        WHEN 'AM' THEN 'Amazonas'
        WHEN 'BA' THEN 'Bahia'
        WHEN 'CE' THEN 'Ceará'
        WHEN 'DF' THEN 'Distrito Federal'
        WHEN 'ES' THEN 'Espírito Santo'
        WHEN 'GO' THEN 'Goiás'
        WHEN 'MA' THEN 'Maranhão'
        WHEN 'MT' THEN 'Mato Grosso'
        WHEN 'MS' THEN 'Mato Grosso do Sul'
        WHEN 'MG' THEN 'Minas Gerais'
        WHEN 'PA' THEN 'Pará'
        WHEN 'PB' THEN 'Paraíba'
        WHEN 'PR' THEN 'Paraná'
        WHEN 'PE' THEN 'Pernambuco'
        WHEN 'PI' THEN 'Piauí'
        WHEN 'RJ' THEN 'Rio de Janeiro'
        WHEN 'RN' THEN 'Rio Grande do Norte'
        WHEN 'RS' THEN 'Rio Grande do Sul'
        WHEN 'RO' THEN 'Rondônia'
        WHEN 'RR' THEN 'Roraima'
        WHEN 'SC' THEN 'Santa Catarina'
        WHEN 'SP' THEN 'Sao Paulo'
        WHEN 'SE' THEN 'Sergipe'
        WHEN 'TO' THEN 'Tocantins'
        ELSE geolocation_state
    END;

-- CHECK STATE MAPPING

SELECT DISTINCT
    geolocation_state,
    geolocation_state_name
FROM geolocation
ORDER BY geolocation_state;


-- CHECK FINAL CITY VALUES

SELECT DISTINCT
    geolocation_city,
    geolocation_state,
    geolocation_state_name
FROM geolocation
ORDER BY geolocation_state;

update geolocation 
set geolocation_city = unaccent(geolocation_city);

-- FINAL NULL CHECK

SELECT
    COUNT(*) FILTER (WHERE geolocation_zip_code_prefix IS NULL)
        AS zip_code_null,
    COUNT(*) FILTER (WHERE geolocation_lat IS NULL)
        AS latitude_null,
    COUNT(*) FILTER (WHERE geolocation_lng IS NULL)
        AS longitude_null,
    COUNT(*) FILTER (WHERE geolocation_city IS NULL)
        AS city_null,
    COUNT(*) FILTER (WHERE geolocation_state IS NULL)
        AS state_null,
    COUNT(*) FILTER (WHERE geolocation_state_name IS NULL)
        AS state_name_null
FROM geolocation;


-- VIEW FINAL CLEANED DATA

SELECT *
FROM geolocation
LIMIT 10;


-- PRODUCT CATEGORY TRANSLATION DATA CLEANING
-- VIEW THE DATA

SELECT *
FROM product_category_translation;


-- CHECK TOTAL ROWS

SELECT COUNT(*) AS total_rows
FROM product_category_translation;


-- CHECK NULL VALUES

SELECT
    COUNT(*) FILTER (WHERE product_category_name IS NULL)
        AS portuguese_category_null,
    COUNT(*) FILTER (WHERE product_category_name_english IS NULL)
        AS english_category_null
FROM product_category_translation;


-- CHECK DUPLICATE PORTUGUESE CATEGORY NAMES

SELECT
    product_category_name,
    COUNT(*) AS duplicate_count
FROM product_category_translation
GROUP BY product_category_name
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


--CHECK DUPLICATE ENGLISH CATEGORY NAMES

SELECT
    product_category_name_english,
    COUNT(*) AS duplicate_count
FROM product_category_translation
GROUP BY product_category_name_english
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- REMOVE EXTRA SPACES FROM PORTUGUESE CATEGORY

UPDATE product_category_translation
SET product_category_name =
    TRIM(product_category_name)
WHERE product_category_name IS NOT NULL;


-- REMOVE EXTRA SPACES FROM ENGLISH CATEGORY

UPDATE product_category_translation
SET product_category_name_english =
    TRIM(product_category_name_english)
WHERE product_category_name_english IS NOT NULL;


-- REPLACE UNDERSCORES WITH SPACES

UPDATE product_category_translation
SET product_category_name =
    REPLACE(product_category_name, '_', ' ')
WHERE product_category_name IS NOT NULL;


UPDATE product_category_translation
SET product_category_name_english =
    REPLACE(product_category_name_english, '_', ' ')
WHERE product_category_name_english IS NOT NULL;


-- STANDARDIZE ENGLISH CATEGORY NAMES

UPDATE product_category_translation
SET product_category_name_english =
    INITCAP(LOWER(TRIM(product_category_name_english)))
WHERE product_category_name_english IS NOT NULL;


-- CHECK FINAL TRANSLATION VALUES

SELECT
    product_category_name,
    product_category_name_english
FROM product_category_translation
ORDER BY product_category_name;


-- CHECK FOR BLANK VALUES

SELECT *
FROM product_category_translation
WHERE TRIM(product_category_name) = ''
   OR TRIM(product_category_name_english) = '';


-- FINAL NULL CHECK

SELECT
    COUNT(*) FILTER (WHERE product_category_name IS NULL)
        AS portuguese_category_null,
    COUNT(*) FILTER (WHERE product_category_name_english IS NULL)
        AS english_category_null
FROM product_category_translation;


-- FINAL ROW COUNT

SELECT COUNT(*) AS total_rows
FROM product_category_translation;


-- FINAL DATA VIEW

SELECT *
FROM product_category_translation
ORDER BY product_category_name;