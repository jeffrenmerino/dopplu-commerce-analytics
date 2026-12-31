select count(*) as rows_found from {{ ref('funnel') }}
having count(*) <> 1000 or sum(previewed) <> 400 or sum(checked_out) <> 150
    or sum(paid) <> 50 or sum(case when variant='A' then 1 else 0 end) <> 500
