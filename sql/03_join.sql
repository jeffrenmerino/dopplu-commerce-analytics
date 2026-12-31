-- Ejecuta después de cargar las tres fuentes. Compara el resultado si cambias LEFT JOIN a JOIN.
WITH clientes AS (
  SELECT user_id, COUNT(*) AS pedidos, SUM(quantity * unit_price) AS gasto
  FROM `dopplu_lab_raw.orders` o
  JOIN `dopplu_lab_raw.order_link` l USING (order_id)
  GROUP BY user_id
)
SELECT v.variant, COUNT(*) AS visitas, COUNT(c.user_id) AS compradores,
       SUM(c.pedidos) AS pedidos, SUM(c.gasto) AS ingresos_todas_las_compras,
       SAFE_DIVIDE(COUNT(c.user_id),COUNT(*)) AS conversion
FROM `dopplu_lab_raw.visits` v LEFT JOIN clientes c USING (user_id)
GROUP BY v.variant ORDER BY v.variant;
