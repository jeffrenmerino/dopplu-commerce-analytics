select user_id from {{ ref('funnel') }}
where variant is null or variant not in ('A','B') or paid > checked_out or checked_out > previewed
   or (paid = 1 and first_revenue_usd <= 0) or (paid = 0 and first_revenue_usd <> 0)
