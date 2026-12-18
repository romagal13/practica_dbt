with source as (
    select * from {{ source('yguazu_drive_csv', 'drenes_fundacion_metadata') }}
),

cleaned as (
    select
        trim(cast(instrument_id as varchar)) as instrument_id,
        trim(cast(location as varchar)) as ubicacion_bloque,
        cast(est_length_m as double) as longitud_estimada_m,
        cast(n_records as integer) as cantidad_registros,
        cast(min_date as date) as fecha_inicio,
        cast(max_date as date) as fecha_fin,
        cast(dry_pct as double) as porcentaje_seco,
        cast(mostly_dry_ge90pct as boolean) as mayormente_seco,
        _airbyte_extracted_at as airbyte_extraido_en
    from source
    where instrument_id is not null
)

select * from cleaned
