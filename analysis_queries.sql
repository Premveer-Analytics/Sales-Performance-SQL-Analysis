-- =============================================================
-- Sales Performance & Returns Analysis: business questions in SQL
-- Dialect: standard SQL with window functions (tested on SQLite;
-- runs on MySQL 8 and PostgreSQL with minor date-function changes)
-- =============================================================

-- Reusable view: one row per order line with revenue, cost and margin
CREATE VIEW v_order_lines AS
SELECT
    o.order_id,
    o.order_date,
    SUBSTR(o.order_date, 1, 7)                                   AS order_month,
    o.channel,
    o.payment_method,
    o.status,
    c.customer_id,
    c.region,
    c.segment,
    p.product_id,
    p.product_name,
    p.category,
    oi.quantity,
    ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0), 2) AS net_revenue,
    oi.quantity * p.unit_cost                                    AS total_cost
FROM order_items oi
JOIN orders    o ON o.order_id    = oi.order_id
JOIN customers c ON c.customer_id = o.customer_id
JOIN products  p ON p.product_id  = oi.product_id;

-- Q1. Headline KPIs (delivered orders only count as realised revenue)
SELECT
    COUNT(DISTINCT order_id)                                       AS delivered_orders,
    ROUND(SUM(net_revenue), 0)                                     AS net_revenue,
    ROUND(SUM(net_revenue - total_cost), 0)                        AS gross_profit,
    ROUND(100.0 * SUM(net_revenue - total_cost) / SUM(net_revenue), 1) AS gross_margin_pct,
    ROUND(SUM(net_revenue) / COUNT(DISTINCT order_id), 0)          AS avg_order_value
FROM v_order_lines
WHERE status = 'Delivered';

-- Q2. Monthly revenue trend with month-over-month growth
WITH monthly AS (
    SELECT order_month, ROUND(SUM(net_revenue), 0) AS revenue
    FROM v_order_lines
    WHERE status = 'Delivered'
    GROUP BY order_month
)
SELECT
    order_month,
    revenue,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY order_month))
          / LAG(revenue) OVER (ORDER BY order_month), 1)           AS mom_growth_pct
FROM monthly
ORDER BY order_month;

-- Q3. Category profitability: where does the profit really come from?
SELECT
    category,
    ROUND(SUM(net_revenue), 0)                                     AS revenue,
    ROUND(SUM(net_revenue - total_cost), 0)                        AS gross_profit,
    ROUND(100.0 * SUM(net_revenue - total_cost) / SUM(net_revenue), 1) AS margin_pct,
    ROUND(100.0 * SUM(net_revenue) / SUM(SUM(net_revenue)) OVER (), 1) AS revenue_share_pct
FROM v_order_lines
WHERE status = 'Delivered'
GROUP BY category
ORDER BY gross_profit DESC;

-- Q4. Return rate by payment method (is Cash on Delivery hurting us?)
SELECT
    payment_method,
    COUNT(*)                                                       AS orders,
    SUM(CASE WHEN status = 'Returned' THEN 1 ELSE 0 END)           AS returned,
    ROUND(100.0 * SUM(CASE WHEN status = 'Returned' THEN 1 ELSE 0 END) / COUNT(*), 1) AS return_rate_pct
FROM orders
GROUP BY payment_method
ORDER BY return_rate_pct DESC;

-- Q5. Revenue lost to returns and cancellations, by category
SELECT
    category,
    ROUND(SUM(CASE WHEN status = 'Returned'  THEN net_revenue ELSE 0 END), 0) AS returned_value,
    ROUND(SUM(CASE WHEN status = 'Cancelled' THEN net_revenue ELSE 0 END), 0) AS cancelled_value
FROM v_order_lines
GROUP BY category
ORDER BY returned_value DESC;

-- Q6. Regional performance and channel mix
SELECT
    region,
    channel,
    COUNT(DISTINCT order_id)                                       AS orders,
    ROUND(SUM(net_revenue), 0)                                     AS revenue,
    RANK() OVER (PARTITION BY region ORDER BY SUM(net_revenue) DESC) AS channel_rank
FROM v_order_lines
WHERE status = 'Delivered'
GROUP BY region, channel
ORDER BY region, channel_rank;

-- Q7. Top 5 products by gross profit
SELECT
    product_name,
    category,
    SUM(quantity)                                                  AS units,
    ROUND(SUM(net_revenue - total_cost), 0)                        AS gross_profit
FROM v_order_lines
WHERE status = 'Delivered'
GROUP BY product_name, category
ORDER BY gross_profit DESC
LIMIT 5;

-- Q8. Discount depth vs margin: are deep discounts worth it?
SELECT
    CASE
        WHEN oi.discount_pct = 0  THEN '0%'
        WHEN oi.discount_pct <= 10 THEN '1-10%'
        WHEN oi.discount_pct <= 20 THEN '11-20%'
        ELSE '21%+'
    END                                                            AS discount_band,
    COUNT(*)                                                       AS order_lines,
    ROUND(100.0 * SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0) - oi.quantity * p.unit_cost)
          / SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100.0)), 1) AS margin_pct
FROM order_items oi
JOIN orders   o ON o.order_id   = oi.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.status = 'Delivered'
GROUP BY discount_band
ORDER BY MIN(oi.discount_pct);

-- Q9. Repeat customers: share of customers and revenue from 2+ orders
WITH per_customer AS (
    SELECT customer_id, COUNT(DISTINCT order_id) AS orders, SUM(net_revenue) AS revenue
    FROM v_order_lines
    WHERE status = 'Delivered'
    GROUP BY customer_id
)
SELECT
    CASE WHEN orders >= 2 THEN 'Repeat (2+ orders)' ELSE 'One-time' END AS customer_type,
    COUNT(*)                                                       AS customers,
    ROUND(100.0 * SUM(revenue) / (SELECT SUM(revenue) FROM per_customer), 1) AS revenue_share_pct
FROM per_customer
GROUP BY customer_type;

-- Q10. Festive season (Oct-Dec) vs rest of year: monthly averages
SELECT
    CASE WHEN SUBSTR(order_month, 6, 2) IN ('10','11','12') THEN 'Festive (Oct-Dec)' ELSE 'Rest of year' END AS period,
    ROUND(SUM(net_revenue) / COUNT(DISTINCT order_month), 0)       AS avg_monthly_revenue,
    ROUND(SUM(net_revenue) / COUNT(DISTINCT order_id), 0)          AS avg_order_value
FROM v_order_lines
WHERE status = 'Delivered'
GROUP BY period;
