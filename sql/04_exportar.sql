-- Una por vez. Guarda como CSV local con el nombre de cada vista.
SELECT * FROM `dopplu_lab_bi.purchases` ORDER BY order_date, order_id;
SELECT * FROM `dopplu_lab_bi.funnel` ORDER BY user_id;
SELECT * FROM `dopplu_lab_bi.cohorts` ORDER BY cohort_month;
SELECT * FROM `dopplu_lab_bi.ab_summary` ORDER BY variant;
