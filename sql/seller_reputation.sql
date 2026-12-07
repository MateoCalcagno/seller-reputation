CREATE OR REPLACE TABLE olist.seller_reputation AS
WITH seller_orders AS (
  SELECT DISTINCT i.seller_id, o.order_id, o.order_status,
         o.order_delivered_customer_date AS delivered_at,
         o.order_estimated_delivery_date AS estimated_at
  FROM olist.items i
  JOIN olist.orders o USING (order_id)
),
order_reviews AS (
  SELECT order_id, AVG(review_score) AS score
  FROM olist.reviews
  GROUP BY order_id
),
per_seller AS (
  SELECT
    s.seller_id,
    COUNT(*)                                 AS total_orders,
    COUNTIF(s.order_status = 'canceled')     AS canceled,
    COUNTIF(s.delivered_at IS NOT NULL)      AS delivered,
    COUNTIF(s.delivered_at > s.estimated_at) AS late,
    COUNT(r.score)                           AS reviews,
    SUM(r.score)                             AS score_sum
  FROM seller_orders s
  LEFT JOIN order_reviews r USING (order_id)
  GROUP BY s.seller_id
),
promedios AS (
  SELECT
    SUM(score_sum) / SUM(reviews)     AS avg_score,
    SUM(late) / SUM(delivered)        AS late_rate,
    SUM(canceled) / SUM(total_orders) AS cancel_rate
  FROM per_seller
),
-- Suavizado bayesiano: con pocas ventas, el vendedor se acerca al promedio general
ajustado AS (
  SELECT p.*,
    (IFNULL(p.score_sum, 0) + 20 * g.avg_score) / (p.reviews + 20) AS adj_score,
    (p.late + 20 * g.late_rate) / (p.delivered + 20)               AS adj_late_rate,
    (p.canceled + 20 * g.cancel_rate) / (p.total_orders + 20)      AS adj_cancel_rate
  FROM per_seller p CROSS JOIN promedios g
)
SELECT
  seller_id, total_orders, reviews,
  ROUND(SAFE_DIVIDE(score_sum, reviews), 2) AS raw_avg_score,
  ROUND(SAFE_DIVIDE(late, delivered), 3)    AS raw_late_rate,
  ROUND(100 * (0.5 * (adj_score - 1) / 4
             + 0.3 * (1 - adj_late_rate)
             + 0.2 * (1 - adj_cancel_rate)), 1) AS reputation_score
FROM ajustado;
