# Yguazú dbt — Pipeline Analítico de Auscultación (Airbyte + MotherDuck + dbt)

Proyecto **dbt** con arquitectura en 3 capas (`staging`, `intermediate`, `marts`) sobre datos de auscultación e hidrometeorología del embalse de Yguazú ingestados mediante **Airbyte** hacia **MotherDuck** (`airbyte_curso`).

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

- **Staging (`views`)**
  - `stg_yguazu_csv__reservoir_level`
  - `stg_yguazu_csv__vt_aforadores`
  - `stg_yguazu_csv__drenes_metadata`
  - `stg_yguazu_excel__precipitation`
  - `stg_yguazu_excel__temperature`
- **Intermediate (`views`)**
  - `int_yguazu__clima_embalse_diario`: cruce diario de cota del embalse, precipitación (incluyendo acumulado móvil de 7 días) y temperatura media/amplitud térmica.
  - `int_yguazu__aforadores_con_embalse`: enriquecimiento de lecturas de aforadores con nivel del embalse y variables climáticas del día.
- **Marts (`tables`)**
  - `obt_auscultacion_diaria`: **One Big Table (OBT)** diaria lista para dashboards.
  - `dim_fecha`: dimensión calendario y estacional.
  - `dim_instrumento`: dimensión unificada de aforadores y drenes de fundación.
  - `fct_lecturas_aforadores`: tabla de hechos a grano `(fecha, instrument_id)`.

## DAG generado por `dbt docs`

![DAG de dbt docs](docs/dbt_dag.png)

## Ejecución

Configurar `~/.dbt/profiles.yml` con el perfil `yguazu_dbt` apuntando a `md:airbyte_curso` y `motherduck_token`, y ejecutar:

```bash
dbt debug
dbt run
dbt test
dbt docs generate
dbt docs serve
```
