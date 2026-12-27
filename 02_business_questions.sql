
-- ZIPPTO NIGHT OWL PROJECT
-- 02 BUSINESS QUESTIONS
-- MySQL 8.0

-- Assumptions:
-- Night = 00:00 to 03:59 IST
-- Launch date = 28 September 2026
-- Use the cleaned, delivered-order dataset.

-- Q1. Total cleaned delivered orders
SELECT COUNT(*) AS delivered_orders
FROM cleaned_orders;

-- Q2. Net GMV by city since launch
SELECT
    city_clean,
    SUM(gmv) AS total_gmv,
    SUM(refund_gmv) AS refunded_gmv,
    SUM(gmv - refund_gmv) AS net_gmv
FROM cleaned_orders
WHERE created_ist >= '2026-09-28 00:00:00'
GROUP BY city_clean
ORDER BY net_gmv DESC;

-- Q3. Night order share
SELECT
    ROUND(
        100.0 * SUM(HOUR(created_ist) BETWEEN 0 AND 3)
        / COUNT(*), 2
    ) AS night_order_share_pct
FROM cleaned_orders
WHERE created_ist >= '2026-09-28 00:00:00';

-- Q4. Average order value: Night vs Day
SELECT
    CASE
        WHEN HOUR(created_ist) BETWEEN 0 AND 3
        THEN 'Night'
        ELSE 'Day'
    END AS period,
    ROUND(AVG(gmv), 2) AS average_order_value
FROM cleaned_orders
WHERE created_ist >= '2026-09-28 00:00:00'
GROUP BY period;

-- Q5. On-time delivery percentage
SELECT
    CASE
        WHEN HOUR(created_ist) BETWEEN 0 AND 3
        THEN 'Night'
        ELSE 'Day'
    END AS period,
    ROUND(
        100.0 * AVG(
            delivered_minutes <= promised_minutes
        ), 2
    ) AS on_time_pct
FROM cleaned_orders
WHERE created_ist >= '2026-09-28 00:00:00'
GROUP BY period;

-- Q6. Contribution margin per order
-- Requires contribution_margin to be calculated
-- using the complete cost allocation methodology.
SELECT
    CASE
        WHEN HOUR(created_ist) BETWEEN 0 AND 3
        THEN 'Night'
        ELSE 'Day'
    END AS period,
    ROUND(AVG(contribution_margin), 2)
        AS contribution_per_order
FROM cleaned_orders
WHERE created_ist >= '2026-09-28 00:00:00'
GROUP BY period;

-- Q7. City with lowest night contribution margin
SELECT
    city_clean,
    COUNT(*) AS night_orders,
    ROUND(AVG(contribution_margin), 2)
        AS contribution_per_night_order
FROM cleaned_orders
WHERE created_ist >= '2026-09-28 00:00:00'
  AND HOUR(created_ist) BETWEEN 0 AND 3
GROUP BY city_clean
ORDER BY contribution_per_night_order ASC;

-- Q8. Night repeat rate
WITH night_customers AS (
    SELECT
        customer_id,
        COUNT(*) AS night_orders
    FROM cleaned_orders
    WHERE created_ist >= '2026-09-28 00:00:00'
      AND HOUR(created_ist) BETWEEN 0 AND 3
    GROUP BY customer_id
)
SELECT
    COUNT(*) AS night_customers,
    SUM(night_orders >= 2) AS repeat_customers,
    ROUND(
        100.0 * SUM(night_orders >= 2) / COUNT(*),
        2
    ) AS night_repeat_rate_pct
FROM night_customers;

-- Q9. Refund rate for Night vs Day
SELECT
    CASE
        WHEN HOUR(created_ist) BETWEEN 0 AND 3
        THEN 'Night'
        ELSE 'Day'
    END AS period,
    ROUND(
        100.0 * SUM(refund_gmv) / NULLIF(SUM(gmv), 0),
        2
    ) AS refund_rate_pct
FROM cleaned_orders
WHERE created_ist >= '2026-09-28 00:00:00'
GROUP BY period;

-- Q10. Duplicate order rows removed
SELECT
    COUNT(*) - COUNT(DISTINCT order_id)
        AS duplicate_rows_removed
FROM orders;

-- Q11. Raw UTC timestamp rows
SELECT
    COUNT(*) AS utc_timestamp_rows
FROM orders
WHERE created_at LIKE '%Z';

-- Q12. Experiment: Night orders per assigned user
WITH night_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS night_order_count
    FROM cleaned_orders
    WHERE created_ist >= '2026-09-28 00:00:00'
      AND HOUR(created_ist) BETWEEN 0 AND 3
    GROUP BY customer_id
),
user_orders AS (
    SELECT
        a.customer_id,
        a.experiment_group,
        COALESCE(n.night_order_count, 0) AS night_orders
    FROM experiment_assignment a
    LEFT JOIN night_orders n
        ON a.customer_id = n.customer_id
)
SELECT
    experiment_group,
    COUNT(*) AS assigned_users,
    SUM(night_orders) AS total_night_orders,
    ROUND(AVG(night_orders), 4)
        AS night_orders_per_user
FROM user_orders
GROUP BY experiment_group;
