with sessions_agg as (
    select
        session_date as fecha,
        utm_source,
        device_type,
        count(*) as sessions
    from {{ ref('stg_maven__website_sessions') }}
    group by session_date, utm_source, device_type
),

orders_agg as (
    select
        order_date as fecha,
        utm_source,
        device_type,
        count(*) as orders,
        sum(items_purchased) as items_sold,
        round(sum(price_usd), 2) as revenue_usd,
        round(sum(margin_usd), 2) as margin_usd,
        round(sum(refunded_usd), 2) as refunded_usd
    from {{ ref('int_maven__orders_enriched') }}
    group by order_date, utm_source, device_type
)

select
    s.fecha,
    s.utm_source,
    s.device_type,
    s.sessions,
    coalesce(o.orders, 0) as orders,
    coalesce(o.items_sold, 0) as items_sold,
    coalesce(o.revenue_usd, 0.0) as revenue_usd,
    coalesce(o.margin_usd, 0.0) as margin_usd,
    coalesce(o.refunded_usd, 0.0) as refunded_usd,
    case
        when s.sessions > 0 then round(100.0 * coalesce(o.orders, 0) / s.sessions, 2)
        else 0.0
    end as conversion_rate_pct
from sessions_agg s
left join orders_agg o
  on s.fecha = o.fecha
 and s.utm_source = o.utm_source
 and s.device_type = o.device_type
