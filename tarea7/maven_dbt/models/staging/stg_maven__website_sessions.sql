select
    cast(website_session_id as bigint) as website_session_id,
    cast(created_at as timestamp) as created_at,
    cast(created_at as date) as session_date,
    cast(user_id as bigint) as user_id,
    cast(is_repeat_session as integer) = 1 as is_repeat_session,
    coalesce(nullif(trim(cast(utm_source as varchar)), ''), 'direct') as utm_source,
    coalesce(nullif(trim(cast(utm_campaign as varchar)), ''), 'none') as utm_campaign,
    coalesce(nullif(trim(cast(utm_content as varchar)), ''), 'none') as utm_content,
    coalesce(nullif(trim(cast(device_type as varchar)), ''), 'unknown') as device_type,
    _airbyte_extracted_at as airbyte_extraido_en
from {{ source('maven_mysql', 'website_sessions') }}
