USE ecommerce_leakage;

-- 1. Overall profit & leakage snapshot (₹ INR)
-- Business question: How much net revenue is lost to COGS, shipping, refunds, and reverse logistics?
SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT r.return_id) AS total_returns,
    ROUND(COUNT(DISTINCT r.return_id) * 100.0 / COUNT(DISTINCT o.order_id), 2) AS return_rate_pct,
    ROUND(SUM(o.net_sales_inr), 2) AS gross_net_sales_inr,
    ROUND(SUM(p.unit_cost_inr * o.quantity), 2) AS total_cogs_inr,
    ROUND(SUM(o.shipping_cost_inr), 2) AS total_forward_shipping_inr,
    ROUND(COALESCE(SUM(r.refund_amount_inr), 0), 2) AS total_refunds_inr,
    ROUND(COALESCE(SUM(r.reverse_logistics_cost_inr), 0), 2) AS total_reverse_logistics_inr,
    ROUND(
        SUM(o.net_sales_inr)
        - SUM(p.unit_cost_inr * o.quantity)
        - SUM(o.shipping_cost_inr)
        - COALESCE(SUM(r.refund_amount_inr), 0)
        - COALESCE(SUM(r.reverse_logistics_cost_inr), 0),
        2
    ) AS net_profit_inr
FROM orders o
JOIN products p ON o.product_id = p.product_id
LEFT JOIN returns r ON o.order_id = r.order_id;


-- 2. Profit leakage by payment mode (COD vs. Prepaid/UPI/Card)
-- Business question: Does Cash on Delivery (COD) trigger higher return rates and reverse logistics losses?
SELECT
    o.payment_mode,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT r.return_id) AS total_returns,
    ROUND(COUNT(DISTINCT r.return_id) * 100.0 / COUNT(DISTINCT o.order_id), 2) AS return_rate_pct,
    ROUND(COALESCE(SUM(r.refund_amount_inr), 0), 2) AS total_refunds_inr,
    ROUND(COALESCE(SUM(r.reverse_logistics_cost_inr), 0), 2) AS reverse_logistics_loss_inr,
    ROUND(
        SUM(o.net_sales_inr)
        - SUM(p.unit_cost_inr * o.quantity)
        - SUM(o.shipping_cost_inr)
        - COALESCE(SUM(r.refund_amount_inr), 0)
        - COALESCE(SUM(r.reverse_logistics_cost_inr), 0),
        2
    ) AS net_profit_inr
FROM orders o
JOIN products p ON o.product_id = p.product_id
LEFT JOIN returns r ON o.order_id = r.order_id
GROUP BY o.payment_mode
ORDER BY reverse_logistics_loss_inr DESC;


-- 3. Profitability by category
-- Business question: Which product categories look strong in sales but lose the most margin after discounts, shipping, and returns?
SELECT
    p.category,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(AVG(o.discount_pct), 2) AS avg_discount_pct,
    ROUND(COUNT(DISTINCT r.return_id) * 100.0 / COUNT(DISTINCT o.order_id), 2) AS return_rate_pct,
    ROUND(SUM(o.net_sales_inr), 2) AS net_sales_inr,
    ROUND(COALESCE(SUM(r.refund_amount_inr + r.reverse_logistics_cost_inr), 0), 2) AS total_return_leakage_inr,
    ROUND(
        SUM(o.net_sales_inr)
        - SUM(p.unit_cost_inr * o.quantity)
        - SUM(o.shipping_cost_inr)
        - COALESCE(SUM(r.refund_amount_inr), 0)
        - COALESCE(SUM(r.reverse_logistics_cost_inr), 0),
        2
    ) AS net_profit_inr
FROM orders o
JOIN products p ON o.product_id = p.product_id
LEFT JOIN returns r ON o.order_id = r.order_id
GROUP BY p.category
ORDER BY net_profit_inr ASC;


-- 4. Top return reasons & cost impact
-- Business question: Which specific return reasons cost the business the most?
SELECT
    r.return_reason,
    COUNT(*) AS return_count,
    ROUND(SUM(r.refund_amount_inr), 2) AS total_refund_inr,
    ROUND(SUM(r.reverse_logistics_cost_inr), 2) AS total_reverse_logistics_inr,
    ROUND(SUM(r.refund_amount_inr + r.reverse_logistics_cost_inr), 2) AS combined_leakage_inr
FROM returns r
GROUP BY r.return_reason
ORDER BY combined_leakage_inr DESC;


-- 5. City-level return & leakage hotspots
-- Business question: Which cities generate the highest return rates and combined return leakage?
SELECT
    o.city,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT r.return_id) AS total_returns,
    ROUND(COUNT(DISTINCT r.return_id) * 100.0 / COUNT(DISTINCT o.order_id), 2) AS return_rate_pct,
    ROUND(COALESCE(SUM(r.refund_amount_inr + r.reverse_logistics_cost_inr), 0), 2) AS return_leakage_inr
FROM orders o
LEFT JOIN returns r ON o.order_id = r.order_id
GROUP BY o.city
ORDER BY return_leakage_inr DESC;