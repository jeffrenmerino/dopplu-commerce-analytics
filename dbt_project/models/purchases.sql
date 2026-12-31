-- Primero ordenamos los pedidos de cada persona. La fecha sola podría empatar.
with linked as (
  select o.order_id, o.order_date, l.user_id, o.product_type, o.customer_segment,
         o.quantity, o.unit_price, o.quantity * o.unit_price as revenue_usd
  from {{ source('lab', 'orders') }} as o
  left join {{ source('lab', 'order_link') }} as l on o.order_id = l.order_id
)
select *,
       row_number() over (partition by user_id order by order_date, order_id) as order_num,
       min(order_date) over (partition by user_id) as first_date
from linked
