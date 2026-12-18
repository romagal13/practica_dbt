-- Verifica que la precipitacion acumulada de 7 dias nunca sea menor que la precipitacion diaria
select
    fecha,
    precipitacion_mm,
    precip_acum_7d_mm
from {{ ref('obt_auscultacion_diaria') }}
where precip_acum_7d_mm + 1e-6 < precipitacion_mm
