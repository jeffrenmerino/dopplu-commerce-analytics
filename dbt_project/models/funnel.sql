-- Evitar duplicar visitantes que hicieron más de una compra.
with first_orders as (
  select user_id, order_id, revenue_usd from {{ ref('purchases') }} where order_num = 1
), steps as (
  select v.*, f.order_id as first_order, f.revenue_usd as first_revenue,
         case when preview_min > visit_min then 1 else 0 end as previewed
  from {{ source('lab', 'visits') }} as v
  left join first_orders as f on v.user_id = f.user_id
), checked as (
  select *, case when previewed = 1 and checkout_min > preview_min then 1 else 0 end as checked_out
  from steps
)
select user_id, variant, previewed, checked_out,
       case when checked_out = 1 and pay_min > checkout_min and first_order is not null
            then 1 else 0 end as paid,
       coalesce(first_revenue,0) as first_revenue_usd
from checked
