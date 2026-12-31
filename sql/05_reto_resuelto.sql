-- Solución. ¿Cuánto aporta la segunda compra al valor observado?
WITH por_persona AS (
 SELECT user_id,
        SUM(CASE WHEN order_num = 1 THEN revenue_usd ELSE 0 END) AS primera,
        SUM(CASE WHEN order_num = 2 THEN revenue_usd ELSE 0 END) AS segunda
 FROM `dopplu_lab_bi.purchases`
 GROUP BY user_id
)
SELECT COUNT(*) AS compradores, COUNTIF(segunda > 0) AS repiten,
       SUM(primera) AS primera_usd, SUM(segunda) AS segunda_usd,
       SAFE_DIVIDE(SUM(segunda), SUM(primera + segunda)) AS peso_segunda
FROM por_persona;
