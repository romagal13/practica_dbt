with fechas as (
    select distinct fecha
    from {{ ref('int_yguazu__clima_embalse_diario') }}
)

select
    fecha,
    extract(year from fecha) as anio,
    extract(quarter from fecha) as trimestre,
    extract(month from fecha) as mes,
    extract(day from fecha) as dia,
    extract(dayofweek from fecha) as dia_semana,
    case
        when extract(month from fecha) in (12, 1, 2) then 'Verano'
        when extract(month from fecha) in (3, 4, 5) then 'Otono'
        when extract(month from fecha) in (6, 7, 8) then 'Invierno'
        else 'Primavera'
    end as estacion
from fechas
order by fecha
