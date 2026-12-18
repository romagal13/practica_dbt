with vt_instruments as (
    select distinct
        instrument_id,
        'Aforador Triangular (VT)' as tipo_instrumento,
        'Galeria / Drenaje' as ubicacion_bloque,
        cast(null as double) as longitud_estimada_m,
        cast(null as double) as porcentaje_seco
    from {{ ref('stg_yguazu_csv__vt_aforadores') }}
),

drenes as (
    select
        instrument_id,
        'Dren de Fundacion' as tipo_instrumento,
        ubicacion_bloque,
        longitud_estimada_m,
        porcentaje_seco
    from {{ ref('stg_yguazu_csv__drenes_metadata') }}
)

select * from vt_instruments
union all
select * from drenes
