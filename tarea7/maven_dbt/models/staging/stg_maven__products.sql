select
    cast(product_id as integer) as product_id,
    cast(created_at as timestamp) as created_at,
    trim(cast(product_name as varchar)) as product_name,
    _airbyte_extracted_at as airbyte_extraido_en
from {{ source('maven_mysql', 'products') }}
