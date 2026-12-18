import os
import subprocess
import time
import duckdb
import requests
from dotenv import load_dotenv
from prefect import flow, get_run_logger, task

load_dotenv(os.path.join(os.path.dirname(__file__), ".env"))


@task(name="Airbyte: Sync MySQL -> MotherDuck", retries=1, retry_delay_seconds=10)
def trigger_airbyte_sync() -> int:
    logger = get_run_logger()
    base_url = os.environ["AIRBYTE_URL"].rstrip("/")
    client_id = os.environ["AIRBYTE_CLIENT_ID"]
    client_secret = os.environ["AIRBYTE_CLIENT_SECRET"]
    connection_id = os.environ["AIRBYTE_CONNECTION_ID"]

    tok_resp = requests.post(
        f"{base_url}/api/v1/applications/token",
        json={"client_id": client_id, "client_secret": client_secret},
        timeout=30,
    )
    tok_resp.raise_for_status()
    token = tok_resp.json()["access_token"]
    headers = {"Authorization": f"Bearer {token}"}

    job_resp = requests.post(
        f"{base_url}/api/public/v1/jobs",
        headers=headers,
        json={"connectionId": connection_id, "jobType": "sync"},
        timeout=30,
    )
    job_resp.raise_for_status()
    job_id = job_resp.json()["jobId"]
    logger.info(f"Airbyte sync iniciado: jobId={job_id}")

    while True:
        status_resp = requests.get(
            f"{base_url}/api/public/v1/jobs/{job_id}",
            headers=headers,
            timeout=30,
        )
        status_resp.raise_for_status()
        data = status_resp.json()
        status = data["status"]
        if status == "succeeded":
            logger.info(f"Airbyte jobId={job_id} completado: {data.get('rowsSynced')} filas")
            return job_id
        if status in ("failed", "cancelled", "incomplete"):
            raise RuntimeError(f"Airbyte jobId={job_id} finalizó con estado {status}")
        time.sleep(5)


@task(name="dbt: Build main_staging y main_marts")
def run_dbt_build(airbyte_job_id: int) -> str:
    logger = get_run_logger()
    project_dir = os.environ["DBT_PROJECT_DIR"]
    dbt_bin = os.environ["DBT_BIN"]

    logger.info(f"Ejecutando dbt build tras Airbyte jobId={airbyte_job_id}")
    res = subprocess.run(
        [dbt_bin, "build"],
        cwd=project_dir,
        capture_output=True,
        text=True,
        check=True,
    )
    logger.info(res.stdout.splitlines()[-3:] if res.stdout else "dbt build OK")
    return "dbt build succeeded"


@task(name="MotherDuck: Verificar esquemas main_staging y main_marts")
def verify_motherduck_schemas(dbt_status: str) -> dict:
    logger = get_run_logger()
    db_name = os.environ["MOTHERDUCK_DB"]
    token = os.environ["MOTHERDUCK_TOKEN"]

    con = duckdb.connect(f"md:{db_name}?motherduck_token={token}")
    rows = con.execute(
        """
        SELECT table_schema, table_name, table_type
        FROM information_schema.tables
        WHERE table_catalog = ?
          AND table_schema IN ('main', 'main_staging', 'main_intermediate', 'main_marts')
        ORDER BY table_schema, table_name
        """,
        [db_name],
    ).fetchall()

    obt_count = con.execute("SELECT COUNT(*) FROM main_marts.obt_auscultacion_diaria").fetchone()[0]
    fct_count = con.execute("SELECT COUNT(*) FROM main_marts.fct_lecturas_aforadores").fetchone()[0]
    con.close()

    summary = {
        "dbt_status": dbt_status,
        "total_objects": len(rows),
        "obt_auscultacion_diaria_rows": obt_count,
        "fct_lecturas_aforadores_rows": fct_count,
    }
    logger.info(f"Verificación MotherDuck: {summary}")
    return summary


@flow(name="yguazu-mysql-airbyte-dbt-pipeline", log_prints=True)
def yguazu_elt_pipeline():
    job_id = trigger_airbyte_sync()
    dbt_status = run_dbt_build(job_id)
    summary = verify_motherduck_schemas(dbt_status)
    print("Pipeline completado:", summary)
    return summary


if __name__ == "__main__":
    yguazu_elt_pipeline()
