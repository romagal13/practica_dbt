with embalse as (
    select * from {{ ref('stg_yguazu_csv__reservoir_level') }}
),

precip as (
    select * from {{ ref('stg_yguazu_excel__precipitation') }}
),

temp as (
    select * from {{ ref('stg_yguazu_excel__temperature') }}
),

joined as (
    select
        e.fecha,
        e.cota_embalse_msnm,
        e.cota_embalse_msnm - lag(e.cota_embalse_msnm) over (order by e.fecha) as delta_embalse_m,
        e.pico_corregido,
        coalesce(p.precipitacion_mm, 0.0) as precipitacion_mm,
        sum(coalesce(p.precipitacion_mm, 0.0)) over (
            order by e.fecha
            rows between 6 preceding and current row
        ) as precip_acum_7d_mm,
        t.temp_min_c,
        t.temp_max_c,
        round((t.temp_min_c + t.temp_max_c) / 2.0, 2) as temp_media_c,
        round(t.temp_max_c - t.temp_min_c, 2) as amplitud_termica_c
    from embalse e
    left join precip p on e.fecha = p.fecha
    left join temp t on e.fecha = t.fecha
)

select * from joined
