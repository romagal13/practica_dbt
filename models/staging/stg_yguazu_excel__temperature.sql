with source as (
    select * from {{ source('yguazu_drive_excel', 'temperature') }}
),

cleaned as (
    select
        cast(date as date) as fecha,
        cast(temp_min_c as double) as temp_min_c,
        cast(temp_max_c as double) as temp_max_c,
        cast(n_sources as integer) as cantidad_fuentes,
        _airbyte_extracted_at as airbyte_extraido_en
    from source
    where date is not null
)

select * from cleaned
