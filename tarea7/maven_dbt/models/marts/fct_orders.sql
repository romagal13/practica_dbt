select
    o.order_id,
    o.order_date,
    extract(year from o.order_date) as year,
    o.website_session_id,
    o.user_id,
    o.primary_product_id,
    p.product_name as primary_product_name,
    o.utm_source,
    o.utm_campaign,
    o.device_type,
    o.is_repeat_session,
    o.items_purchased,
    o.price_usd,
    o.cogs_usd,
    o.margin_usd,
    o.refunded_usd,
    o.net_revenue_usd,
    o.has_refund
from {{ ref('int_maven__orders_enriched') }} o
left join {{ ref('dim_products') }} p
  on o.primary_product_id = p.product_id
