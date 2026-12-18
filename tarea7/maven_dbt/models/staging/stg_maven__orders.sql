select
    cast(order_id as bigint) as order_id,
    cast(created_at as timestamp) as created_at,
    cast(created_at as date) as order_date,
    cast(website_session_id as bigint) as website_session_id,
    cast(user_id as bigint) as user_id,
    cast(primary_product_id as integer) as primary_product_id,
    cast(items_purchased as integer) as items_purchased,
    cast(price_usd as double) as price_usd,
    cast(cogs_usd as double) as cogs_usd,
    cast(price_usd - cogs_usd as double) as margin_usd,
    _airbyte_extracted_at as airbyte_extraido_en
from {{ source('maven_mysql', 'orders') }}
