import csv
import os
import time
import pymysql

DATA_DIR = os.path.join(os.path.dirname(__file__), "..", "tarea4", "upload_drive")

conn = None
for _ in range(30):
    try:
        conn = pymysql.connect(
            host="127.0.0.1",
            port=3306,
            user="airbyte",
            password="airbyte_password",
            database="yguazu_mysql",
            autocommit=True,
        )
        break
    except Exception:
        time.sleep(2)

if conn is None:
    raise RuntimeError("No se pudo conectar a MySQL en 127.0.0.1:3306")

cur = conn.cursor()

cur.execute("""
CREATE TABLE IF NOT EXISTS reservoir_level (
    date DATE PRIMARY KEY,
    reservoir_level_masl DOUBLE NOT NULL,
    source_type VARCHAR(64),
    n_sources INT,
    max_diff DOUBLE,
    spike_corrected BOOLEAN
)
""")

cur.execute("""
CREATE TABLE IF NOT EXISTS vt_aforadores (
    id INT AUTO_INCREMENT PRIMARY KEY,
    instrument_id VARCHAR(32) NOT NULL,
    date DATE NOT NULL,
    flow_l_min DOUBLE
)
""")

cur.execute("""
CREATE TABLE IF NOT EXISTS drenes_fundacion_metadata (
    instrument_id VARCHAR(32) PRIMARY KEY,
    location VARCHAR(32),
    est_length_m DOUBLE,
    n_records INT,
    min_date DATE,
    max_date DATE,
    dry_pct DOUBLE,
    mostly_dry_ge90pct BOOLEAN
)
""")

cur.execute("""
CREATE TABLE IF NOT EXISTS precipitation (
    date DATE PRIMARY KEY,
    precipitation_mm DOUBLE,
    n_sources INT,
    max_diff DOUBLE
)
""")

cur.execute("""
CREATE TABLE IF NOT EXISTS temperature (
    date DATE PRIMARY KEY,
    temp_min_c DOUBLE,
    temp_max_c DOUBLE,
    n_sources INT
)
""")


def load_csv(filename, table, cols, transform=None):
    cur.execute(f"TRUNCATE TABLE {table}")
    path = os.path.join(DATA_DIR, filename)
    rows = []
    with open(path, newline="", encoding="utf-8") as f:
        for r in csv.DictReader(f):
            rows.append(transform(r) if transform else [r[c] if r[c] != "" else None for c in cols])
    placeholders = ",".join(["%s"] * len(cols))
    cur.executemany(f"INSERT INTO {table} ({','.join(cols)}) VALUES ({placeholders})", rows)
    print(f"Loaded {len(rows)} rows into {table}")


load_csv(
    "reservoir_level.csv",
    "reservoir_level",
    ["date", "reservoir_level_masl", "source_type", "n_sources", "max_diff", "spike_corrected"],
    lambda r: [
        r["date"],
        float(r["reservoir_level_masl"]),
        r["source_type"],
        int(float(r["n_sources"])) if r["n_sources"] else None,
        float(r["max_diff"]) if r["max_diff"] else None,
        r["spike_corrected"].lower() == "true",
    ],
)

load_csv(
    "vt_aforadores.csv",
    "vt_aforadores",
    ["instrument_id", "date", "flow_l_min"],
    lambda r: [r["instrument_id"], r["date"], float(r["flow_l_min"]) if r["flow_l_min"] else None],
)

load_csv(
    "drenes_fundacion_metadata.csv",
    "drenes_fundacion_metadata",
    ["instrument_id", "location", "est_length_m", "n_records", "min_date", "max_date", "dry_pct", "mostly_dry_ge90pct"],
    lambda r: [
        r["instrument_id"],
        r["location"],
        float(r["est_length_m"]) if r["est_length_m"] else None,
        int(float(r["n_records"])) if r["n_records"] else None,
        r["min_date"] or None,
        r["max_date"] or None,
        float(r["dry_pct"]) if r["dry_pct"] else None,
        r["mostly_dry_ge90pct"].lower() == "true",
    ],
)

load_csv(
    "precipitation.csv",
    "precipitation",
    ["date", "precipitation_mm", "n_sources", "max_diff"],
    lambda r: [
        r["date"],
        float(r["precipitation_mm"]) if r["precipitation_mm"] else None,
        int(float(r["n_sources"])) if r["n_sources"] else None,
        float(r["max_diff"]) if r["max_diff"] else None,
    ],
)

load_csv(
    "temperature.csv",
    "temperature",
    ["date", "temp_min_c", "temp_max_c", "n_sources"],
    lambda r: [
        r["date"],
        float(r["temp_min_c"]) if r["temp_min_c"] else None,
        float(r["temp_max_c"]) if r["temp_max_c"] else None,
        int(float(r["n_sources"])) if r["n_sources"] else None,
    ],
)

cur.close()
conn.close()
print("MySQL seed completed!")
