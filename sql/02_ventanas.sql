-- Se puede hacer con el CSV original, sin simular personas. Predice el top 1 de cada mes.
WITH ventas AS (
  SELECT DATE_TRUNC(order_date, MONTH) AS mes, product_type,
         SUM(quantity * unit_price) AS ingresos
  FROM `dopplu_training_final.orders`
  GROUP BY mes, product_type
), ranking AS (
  SELECT mes, product_type, ingresos,
         SUM(ingresos) OVER (PARTITION BY mes) AS total_mes,
         ROW_NUMBER() OVER (PARTITION BY mes ORDER BY ingresos DESC, product_type) AS posicion
  FROM ventas
)
SELECT *, ROUND(100 * SAFE_DIVIDE(ingresos, total_mes),2) AS participacion_pct
FROM ranking
ORDER BY mes, posicion;
