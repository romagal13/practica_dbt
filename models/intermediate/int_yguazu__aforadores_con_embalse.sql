with aforadores as (
    select * from {{ ref('stg_yguazu_csv__vt_aforadores') }}
),

clima_embalse as (
    select * from {{ ref('int_yguazu__clima_embalse_diario') }}
),

enriched as (
    select
        a.fecha,
        a.instrument_id,
        a.caudal_l_min,
        c.cota_embalse_msnm,
        c.delta_embalse_m,
        c.precipitacion_mm,
        c.precip_acum_7d_mm,
        c.temp_min_c,
        c.temp_max_c,
        c.temp_media_c
    from aforadores a
    left join clima_embalse c on a.fecha = c.fecha
)

select * from enriched
