-- Asigna el nivel de reputación a cada vendedor (resultado exportado a CSV para Tableau)
SELECT *,
  CASE
    WHEN total_orders < 5 THEN 'Sin reputación aún'
    WHEN pct >= 0.50 THEN 'Verde'
    WHEN pct >= 0.15 THEN 'Amarillo'
    ELSE 'Rojo'
  END AS nivel
FROM (
  SELECT *,
    PERCENT_RANK() OVER (
      PARTITION BY total_orders >= 5
      ORDER BY reputation_score
    ) AS pct
  FROM olist.seller_reputation
)
ORDER BY reputation_score DESC;
