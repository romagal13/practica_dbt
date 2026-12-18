with source as (
    select * from {{ source('yguazu_drive_excel', 'precipitation') }}
),

cleaned as (
    select
        cast(date as date) as fecha,
        cast(precipitation_mm as double) as precipitacion_mm,
        cast(n_sources as integer) as cantidad_fuentes,
        cast(max_diff as double) as diferencia_maxima,
        _airbyte_extracted_at as airbyte_extraido_en
    from source
    where date is not null
)

select * from cleaned
