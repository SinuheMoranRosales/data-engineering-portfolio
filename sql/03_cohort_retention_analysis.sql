WITH customer_first_purchase AS (
    -- 1. Determinar el mes de la primera compra de cada cliente (cohorte)
    SELECT
        c.customer_unique_id,
        MIN(DATE_TRUNC(DATE(o.order_purchase_timestamp), MONTH)) AS cohort_month
    FROM `my-new-data-analysis-project.olist_raw.orders` o
    JOIN `my-new-data-analysis-project.olist_raw.customers` c 
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

customer_orders AS (
    -- 2. Identificar todos los meses en los que compró cada cliente
    SELECT
        c.customer_unique_id,
        DATE_TRUNC(DATE(o.order_purchase_timestamp), MONTH) AS order_month
    FROM `my-new-data-analysis-project.olist_raw.orders` o
    JOIN `my-new-data-analysis-project.olist_raw.customers` c 
        ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1, 2
),

cohort_activity AS (
    -- 3. Calcular el índice del mes transcurrido (Month 0, Month 1, Month 2, etc.)
    SELECT
        co.customer_unique_id,
        fp.cohort_month,
        co.order_month,
        DATE_DIFF(co.order_month, fp.cohort_month, MONTH) AS month_number
    FROM customer_orders co
    JOIN customer_first_purchase fp 
        ON co.customer_unique_id = fp.customer_unique_id
)

-- 4. Métricas agregadas por cohorte
SELECT
    cohort_month,
    month_number,
    COUNT(DISTINCT customer_unique_id) AS active_customers
FROM cohort_activity
GROUP BY 1, 2
ORDER BY cohort_month ASC, month_number ASC;
