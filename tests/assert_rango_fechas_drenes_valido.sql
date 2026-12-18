-- Verifica integridad de rangos de fechas y porcentajes en la metadata de drenes
select
    instrument_id,
    fecha_inicio,
    fecha_fin,
    porcentaje_seco
from {{ ref('stg_yguazu_csv__drenes_metadata') }}
where fecha_fin < fecha_inicio
   or porcentaje_seco < 0
   or porcentaje_seco > 100
