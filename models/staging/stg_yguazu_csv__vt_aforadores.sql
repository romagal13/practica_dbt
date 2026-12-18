with source as (
    select * from {{ source('yguazu_drive_csv', 'vt_aforadores') }}
),

cleaned as (
    select
        trim(cast(instrument_id as varchar)) as instrument_id,
        cast(date as date) as fecha,
        cast(flow_l_min as double) as caudal_l_min,
        _airbyte_extracted_at as airbyte_extraido_en
    from source
    where date is not null
      and instrument_id is not null
)

select * from cleaned
