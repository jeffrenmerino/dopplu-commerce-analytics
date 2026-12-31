-- En BigQuery selecciona tu proyecto activo. El script asume el dataset de tu video.
SELECT COUNT(*) AS filas, COUNT(DISTINCT order_id) AS pedidos,
       SUM(quantity) AS figuras, SUM(unit_price) AS suma_incorrecta,
       SUM(quantity * unit_price) AS ingresos_simulados,
       MAX(order_date) AS ultimo_dia
FROM `dopplu_training_final.orders`;
