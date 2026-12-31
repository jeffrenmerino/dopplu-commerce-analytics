select count(*) as rows_found from {{ ref('purchases') }}
having count(*) <> 60 or sum(quantity) <> 66 or sum(revenue_usd) <> 7194
    or count(distinct user_id) <> 50 or min(quantity) < 1
