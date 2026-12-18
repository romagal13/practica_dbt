with source as (
    select * from {{ source('yguazu_drive_csv', 'reservoir_level') }}
),

cleaned as (
    select
        cast(date as date) as fecha,
        cast(reservoir_level_masl as double) as cota_embalse_msnm,
        cast(source_type as varchar) as tipo_fuente,
        cast(n_sources as integer) as cantidad_fuentes,
        cast(max_diff as double) as diferencia_maxima,
        cast(spike_corrected as boolean) as pico_corregido,
        _airbyte_extracted_at as airbyte_extraido_en
    from source
    where date is not null
)

select * from cleaned
