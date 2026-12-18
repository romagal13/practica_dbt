select
    cast(order_item_id as bigint) as order_item_id,
    cast(created_at as timestamp) as created_at,
    cast(order_id as bigint) as order_id,
    cast(product_id as integer) as product_id,
    cast(is_primary_item as integer) = 1 as is_primary_item,
    cast(price_usd as double) as price_usd,
    cast(cogs_usd as double) as cogs_usd,
    _airbyte_extracted_at as airbyte_extraido_en
from {{ source('maven_mysql', 'order_items') }}
