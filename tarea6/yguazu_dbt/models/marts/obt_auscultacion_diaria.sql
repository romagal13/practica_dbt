with clima as (
    select * from {{ ref('int_yguazu__clima_embalse_diario') }}
),

aforadores_agg as (
    select
        fecha,
        count(distinct instrument_id) as aforadores_activos,
        round(sum(caudal_l_min), 2) as caudal_total_vt_l_min,
        round(avg(caudal_l_min), 2) as caudal_promedio_vt_l_min,
        round(max(caudal_l_min), 2) as caudal_max_vt_l_min
    from {{ ref('stg_yguazu_csv__vt_aforadores') }}
    where caudal_l_min is not null
    group by fecha
)

select
    c.fecha,
    extract(year from c.fecha) as anio,
    extract(month from c.fecha) as mes,
    c.cota_embalse_msnm,
    round(c.delta_embalse_m, 3) as delta_embalse_m,
    c.pico_corregido,
    c.precipitacion_mm,
    round(c.precip_acum_7d_mm, 2) as precip_acum_7d_mm,
    c.temp_min_c,
    c.temp_max_c,
    c.temp_media_c,
    c.amplitud_termica_c,
    coalesce(a.aforadores_activos, 0) as aforadores_activos,
    a.caudal_total_vt_l_min,
    a.caudal_promedio_vt_l_min,
    a.caudal_max_vt_l_min
from clima c
left join aforadores_agg a on c.fecha = a.fecha
order by c.fecha
