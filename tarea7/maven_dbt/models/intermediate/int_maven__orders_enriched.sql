with orders as (
    select * from {{ ref('stg_maven__orders') }}
),

sessions as (
    select
        website_session_id,
        utm_source,
        utm_campaign,
        device_type,
        is_repeat_session
    from {{ ref('stg_maven__website_sessions') }}
),

refunds as (
    select
        order_id,
        sum(refund_amount_usd) as refunded_usd,
        count(*) as refund_items_count
    from {{ ref('stg_maven__order_item_refunds') }}
    group by order_id
)

select
    o.order_id,
    o.created_at,
    o.order_date,
    o.website_session_id,
    o.user_id,
    o.primary_product_id,
    coalesce(s.utm_source, 'unknown') as utm_source,
    coalesce(s.utm_campaign, 'none') as utm_campaign,
    coalesce(s.device_type, 'unknown') as device_type,
    coalesce(s.is_repeat_session, false) as is_repeat_session,
    o.items_purchased,
    o.price_usd,
    o.cogs_usd,
    o.margin_usd,
    coalesce(r.refunded_usd, 0.0) as refunded_usd,
    round(o.price_usd - coalesce(r.refunded_usd, 0.0), 2) as net_revenue_usd,
    coalesce(r.refund_items_count, 0) > 0 as has_refund
from orders o
left join sessions s on o.website_session_id = s.website_session_id
left join refunds r on o.order_id = r.order_id
