select
    cast(order_item_refund_id as bigint) as order_item_refund_id,
    cast(created_at as timestamp) as created_at,
    cast(order_item_id as bigint) as order_item_id,
    cast(order_id as bigint) as order_id,
    cast(refund_amount_usd as double) as refund_amount_usd,
    _airbyte_extracted_at as airbyte_extraido_en
from {{ source('maven_mysql', 'order_item_refunds') }}
