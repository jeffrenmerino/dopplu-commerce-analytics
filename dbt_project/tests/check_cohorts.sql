select count(*) as rows_found from {{ ref('cohorts') }}
having count(*) <> 3 or sum(buyers) <> 50 or count(repeat_rate_m1) <> 1
    or sum(repeat_buyers_m1) <> 5
