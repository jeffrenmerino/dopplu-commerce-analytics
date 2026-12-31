-- Ventana cerrada a 12 de noviembre de 2026, fecha de corte de este ejercicio.
with months as (
  select user_id, date_trunc(first_date, month) as cohort_month,
         date_trunc(order_date, month) as purchase_month
  from {{ ref('purchases') }}
), people as (
  select cohort_month, user_id,
         max(case when date_diff(purchase_month,cohort_month,month)=1 then 1 else 0 end) as returned_m1
  from months
  group by cohort_month, user_id
)
select cohort_month, count(*) as buyers,
       case when last_day(date_add(cohort_month, interval 1 month)) <= date '2026-11-12'
            then sum(returned_m1) end as repeat_buyers_m1,
       case when last_day(date_add(cohort_month, interval 1 month)) <= date '2026-11-12'
            then 1.0 * sum(returned_m1) / count(*) end as repeat_rate_m1
from people
group by cohort_month
