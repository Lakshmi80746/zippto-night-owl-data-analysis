SELECT COUNT(*) AS total_raw_rows
FROM orders;

-- 2. Check duplicate order IDs
SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 3. Check order status
SELECT
    status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY status;

-- 4. Standardize city names
SELECT
    LOWER(TRIM(city)) AS original_city,
    CASE
        WHEN LOWER(TRIM(city))
            IN ('bengaluru','bangalore','blr')
            THEN 'Bengaluru'
        WHEN LOWER(TRIM(city))
            IN ('mumbai','bombay')
            THEN 'Mumbai'
        WHEN LOWER(TRIM(city))
            IN ('gurugram','gurgaon')
            THEN 'Gurugram'
        WHEN LOWER(TRIM(city))
            IN ('hyderabad','hyd')
            THEN 'Hyderabad'
        ELSE 'Unknown'
    END AS standardized_city,
    COUNT(*) AS row_count
FROM orders
GROUP BY 1, 2;

-- 5. Identify UTC timestamps
SELECT
    COUNT(*) AS utc_rows
FROM orders
WHERE created_at LIKE '%Z';

-- 6. Convert timestamps to IST
SELECT
    order_id,
    created_at,
    CASE
        WHEN created_at LIKE '%Z'
        THEN DATE_ADD(
            STR_TO_DATE(
                REPLACE(created_at, 'Z', ''),
                '%Y-%m-%dT%H:%i:%s'
            ),
            INTERVAL 330 MINUTE
        )
        ELSE STR_TO_DATE(
            created_at,
            '%Y-%m-%d %H:%i:%s'
        )
    END AS created_ist
FROM orders;

-- 7. Identify test orders
SELECT COUNT(*) AS test_orders
FROM orders
WHERE is_test = TRUE;

-- 8. Identify refund records
SELECT
    order_id,
    gmv,
    status
FROM orders
WHERE status = 'REFUNDED';

-- 9. Check missing values
SELECT
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(city IS NULL) AS missing_city,
    SUM(created_at IS NULL) AS missing_timestamp
FROM orders;
