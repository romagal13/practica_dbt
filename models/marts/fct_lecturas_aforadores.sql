select
    md5(cast(fecha as varchar) || '|' || instrument_id) as lectura_id,
    fecha,
    instrument_id,
    caudal_l_min,
    cota_embalse_msnm,
    round(delta_embalse_m, 3) as delta_embalse_m,
    precipitacion_mm,
    round(precip_acum_7d_mm, 2) as precip_acum_7d_mm,
    temp_media_c
from {{ ref('int_yguazu__aforadores_con_embalse') }}
