# Yguazú dbt — Pipeline Analítico de Auscultación (Airbyte + MotherDuck + dbt)

Proyecto **dbt** con arquitectura en 3 capas (`staging`, `intermediate`, `marts`), pruebas de calidad de datos (`dbt build`) y documentación completa sobre datos de auscultación e hidrometeorología del embalse de Yguazú ingestados mediante **Airbyte** hacia **MotherDuck** (`airbyte_curso`).

## Fuentes (Airbyte → MotherDuck)

Declaradas en [`models/staging/_sources.yml`](models/staging/_sources.yml):

1. **`yguazu_drive_csv`** (`source-google-drive`, formato CSV):
   - `reservoir_level`: cota diaria del embalse (msnm).
   - `vt_aforadores`: caudales medidos en aforadores triangulares (`VT-1` a `VT-11`, L/min).
   - `drenes_fundacion_metadata`: catálogo y metadata de drenes de fundación.
2. **`yguazu_drive_excel`** (`source-google-drive`, formato Excel):
   - `precipitation`: precipitación diaria (mm).
   - `temperature`: temperatura mínima y máxima diaria (°C).

## Arquitectura en 3 capas

- **Staging (`views`)** — [`models/staging/stg_models.yml`](models/staging/stg_models.yml):
  - `stg_yguazu_csv__reservoir_level`, `stg_yguazu_csv__vt_aforadores`, `stg_yguazu_csv__drenes_metadata`, `stg_yguazu_excel__precipitation`, `stg_yguazu_excel__temperature`
- **Intermediate (`views`)** — [`models/intermediate/int_models.yml`](models/intermediate/int_models.yml):
  - `int_yguazu__clima_embalse_diario`, `int_yguazu__aforadores_con_embalse`
- **Marts (`tables`)** — [`models/marts/marts.yml`](models/marts/marts.yml):
  - `obt_auscultacion_diaria` (OBT diaria), `dim_fecha`, `dim_instrumento`, `fct_lecturas_aforadores`

## Calidad de datos y pruebas (`dbt build` — 68/68 PASS)

- **Paquetes (`packages.yml`):** `metaplane/dbt_expectations` (`0.10.10`) y `godatadriven/dbt_date` (`0.21.0`).
- **Tests genéricos:** `unique`, `not_null`, `accepted_values` y `relationships`.
- **Tests de `dbt-expectations`:** `expect_table_row_count_to_be_between`, `expect_table_column_count_to_be_between`, `expect_column_values_to_be_between` (cota del embalse, precipitación, caudal) y `expect_column_pair_values_A_to_be_greater_than_B` (`temp_max_c >= temp_min_c`).
- **Singular tests personalizados (`tests/`):**
  - [`assert_precip_acum_7d_ge_diaria.sql`](tests/assert_precip_acum_7d_ge_diaria.sql)
  - [`assert_fct_aforadores_total_coincide_obt.sql`](tests/assert_fct_aforadores_total_coincide_obt.sql)
  - [`assert_rango_fechas_drenes_valido.sql`](tests/assert_rango_fechas_drenes_valido.sql)

## DAG generado por `dbt docs`

![DAG de dbt docs](docs/dbt_dag.png)

## Ejecución

Configurar `~/.dbt/profiles.yml` con el perfil `yguazu_dbt` apuntando a `md:airbyte_curso` y `motherduck_token`, y ejecutar:

```bash
dbt deps
dbt build
dbt docs generate
dbt docs serve
```
