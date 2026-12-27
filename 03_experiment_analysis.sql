
-- ZIPPTO NIGHT OWL PROJECT
-- 03 EXPERIMENT ANALYSIS

-- 1. Check experiment group sizes
SELECT
    experiment_group,
    COUNT(DISTINCT customer_id) AS assigned_users
FROM experiment_assignment
GROUP BY experiment_group;

-- 2. Check city balance
SELECT
    a.experiment_group,
    c.city,
    COUNT(DISTINCT a.customer_id) AS users
FROM experiment_assignment a
JOIN customers c
    ON a.customer_id = c.customer_id
GROUP BY a.experiment_group, c.city
ORDER BY c.city, a.experiment_group;

-- 3. Night orders per assigned user
WITH night_orders AS (
    SELECT
        customer_id,
        COUNT(*) AS order_count
    FROM cleaned_orders
    WHERE created_ist >= '2026-09-28 00:00:00'
      AND HOUR(created_ist) BETWEEN 0 AND 3
    GROUP BY customer_id
)
SELECT
    a.experiment_group,
    COUNT(*) AS assigned_users,
    SUM(COALESCE(n.order_count, 0)) AS total_orders,
    AVG(COALESCE(n.order_count, 0)) AS orders_per_user
FROM experiment_assignment a
LEFT JOIN night_orders n
    ON a.customer_id = n.customer_id
GROUP BY a.experiment_group;

-- 4. Night conversion by group
WITH night_customers AS (
    SELECT DISTINCT customer_id
    FROM cleaned_orders
    WHERE created_ist >= '2026-09-28 00:00:00'
      AND HOUR(created_ist) BETWEEN 0 AND 3
)
SELECT
    a.experiment_group,
    COUNT(*) AS assigned_users,
    SUM(n.customer_id IS NOT NULL) AS converted_users,
    ROUND(
        100.0 * SUM(n.customer_id IS NOT NULL) / COUNT(*),
        2
    ) AS conversion_pct
FROM experiment_assignment a
LEFT JOIN night_customers n
    ON a.customer_id = n.customer_id
GROUP BY a.experiment_group;

-- 5. AOV by experiment group
SELECT
    a.experiment_group,
    ROUND(AVG(o.gmv), 2) AS average_order_value,
    COUNT(*) AS night_orders
FROM cleaned_orders o
JOIN experiment_assignment a
    ON o.customer_id = a.customer_id
WHERE o.created_ist >= '2026-09-28 00:00:00'
  AND HOUR(o.created_ist) BETWEEN 0 AND 3
GROUP BY a.experiment_group;

-- 6. Contribution margin by group
SELECT
    a.experiment_group,
    ROUND(AVG(o.contribution_margin), 2)
        AS average_contribution_per_order,
    COUNT(*) AS night_orders
FROM cleaned_orders o
JOIN experiment_assignment a
    ON o.customer_id = a.customer_id
WHERE o.created_ist >= '2026-09-28 00:00:00'
  AND HOUR(o.created_ist) BETWEEN 0 AND 3
GROUP BY a.experiment_group;

-- 7. Weekly experiment trend
SELECT
    YEARWEEK(o.created_ist, 3) AS week_number,
    a.experiment_group,
    COUNT(*) AS night_orders,
    COUNT(DISTINCT a.customer_id) AS assigned_users
FROM cleaned_orders o
JOIN experiment_assignment a
    ON o.customer_id = a.customer_id
WHERE o.created_ist >= '2026-09-28 00:00:00'
  AND HOUR(o.created_ist) BETWEEN 0 AND 3
GROUP BY week_number, a.experiment_group
ORDER BY week_number, a.experiment_group;
