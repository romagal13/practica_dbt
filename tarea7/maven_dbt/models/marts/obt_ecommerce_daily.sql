select
    fecha as date_day,
    extract(year from fecha) as year,
    extract(month from fecha) as month,
    utm_source,
    device_type,
    sessions,
    orders,
    items_sold,
    revenue_usd,
    margin_usd,
    refunded_usd,
    round(revenue_usd - refunded_usd, 2) as net_revenue_usd,
    conversion_rate_pct
from {{ ref('int_maven__daily_sessions_orders') }}
order by fecha, utm_source, device_type
