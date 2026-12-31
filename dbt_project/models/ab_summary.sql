select variant, count(*) as visitors, sum(previewed) as previews,
       sum(checked_out) as checkouts, sum(paid) as buyers,
       1.0 * sum(paid) / nullif(count(*),0) as conversion
from {{ ref('funnel') }}
group by variant
