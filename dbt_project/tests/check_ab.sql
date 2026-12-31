select count(*) as rows_found from {{ ref('ab_summary') }}
having count(*) <> 2 or min(visitors) <> 500 or sum(buyers) <> 50
