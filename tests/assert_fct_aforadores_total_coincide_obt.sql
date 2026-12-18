-- Reconciliacion entre la tabla de hechos y la OBT: la suma diaria de caudales debe coincidir
with fct_agg as (
    select
        fecha,
        sum(caudal_l_min) as suma_fct
    from {{ ref('fct_lecturas_aforadores') }}
    where caudal_l_min is not null
    group by fecha
),

obt as (
    select
        fecha,
        caudal_total_vt_l_min
    from {{ ref('obt_auscultacion_diaria') }}
    where caudal_total_vt_l_min is not null
)

select
    coalesce(f.fecha, o.fecha) as fecha,
    f.suma_fct,
    o.caudal_total_vt_l_min
from fct_agg f
full outer join obt o on f.fecha = o.fecha
where abs(coalesce(f.suma_fct, -1) - coalesce(o.caudal_total_vt_l_min, -1)) > 0.05
