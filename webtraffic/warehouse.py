"""Warehouse build: DDL, load, data-quality checks and query helpers."""

from __future__ import annotations

import re
from dataclasses import dataclass
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = ROOT / "data"
SQL_DIR = ROOT / "sql"


class DataQualityError(RuntimeError):
    """Raised when the loaded warehouse fails one or more checks."""


@dataclass(frozen=True)
class Check:
    name: str
    sql: str  # must return a single integer: the number of offending rows


CHECKS = [
    Check("fact rows loaded", "SELECT CASE WHEN count(*) = 0 THEN 1 ELSE 0 END FROM fact_traffic"),
    Check(
        "no null keys in fact",
        """SELECT count(*) FROM fact_traffic
           WHERE session_id IS NULL OR date_key IS NULL OR source_key IS NULL
              OR device_key IS NULL OR location_key IS NULL""",
    ),
    Check(
        "session ids unique",
        "SELECT count(*) - count(DISTINCT session_id) FROM fact_traffic",
    ),
    Check(
        "device keys resolve",
        """SELECT count(*) FROM fact_traffic f
           LEFT JOIN dim_device d USING (device_key) WHERE d.device_key IS NULL""",
    ),
    Check(
        "location keys resolve",
        """SELECT count(*) FROM fact_traffic f
           LEFT JOIN dim_geo g USING (location_key) WHERE g.location_key IS NULL""",
    ),
    Check(
        "source keys resolve",
        """SELECT count(*) FROM fact_traffic f
           LEFT JOIN dim_source s USING (source_key) WHERE s.source_key IS NULL""",
    ),
    Check(
        "dates resolve",
        """SELECT count(*) FROM fact_traffic f
           LEFT JOIN dim_date d USING (date_key) WHERE d.date_key IS NULL""",
    ),
    Check(
        "non-negative session duration",
        "SELECT count(*) FROM fact_traffic WHERE session_duration_sec < 0",
    ),
    Check(
        "at least one page view per session",
        "SELECT count(*) FROM fact_traffic WHERE page_views < 1",
    ),
    Check(
        "bounce flag matches page views",
        "SELECT count(*) FROM fact_traffic WHERE is_bounce <> (page_views < 2)",
    ),
]


def _statements(path: Path, **params: str) -> list[str]:
    text = path.read_text(encoding="utf-8")
    for key, value in params.items():
        text = text.replace("{" + key + "}", value)
    text = re.sub(r"--[^\n]*", "", text)
    return [s.strip() for s in text.split(";") if s.strip()]


def build_warehouse(
    database: str | Path = ":memory:",
    data_dir: Path = DATA_DIR,
    check: bool = True,
) -> duckdb.DuckDBPyConnection:
    """Create the star schema, load the CSVs and (optionally) run quality checks."""
    if database != ":memory:":
        Path(database).unlink(missing_ok=True)
    con = duckdb.connect(str(database))
    for path in sorted((SQL_DIR / "ddl").glob("*.sql")):
        for stmt in _statements(path, data_dir=Path(data_dir).as_posix()):
            con.execute(stmt)
    if check:
        failures = [f"{name}: {n} rows" for name, n in run_quality_checks(con).items() if n]
        if failures:
            raise DataQualityError("; ".join(failures))
    return con


def run_quality_checks(con: duckdb.DuckDBPyConnection) -> dict[str, int]:
    """Return {check name: offending row count}. Zero means the check passed."""
    return {c.name: int(con.execute(c.sql).fetchone()[0]) for c in CHECKS}


@dataclass(frozen=True)
class AnalysisQuery:
    name: str
    title: str
    columns: list[str]
    sql: str


def analysis_queries() -> list[AnalysisQuery]:
    """Every query in sql/analysis, with the title and columns from its header."""
    queries = []
    for path in sorted((SQL_DIR / "analysis").glob("*.sql")):
        text = path.read_text(encoding="utf-8")
        title = re.search(r"^-- (.+)$", text, re.M).group(1)
        columns = re.search(r"^-- columns: (.+)$", text, re.M).group(1)
        queries.append(
            AnalysisQuery(
                name=path.stem,
                title=title,
                columns=[c.strip() for c in columns.split(",")],
                sql=_statements(path)[0],
            )
        )
    return queries
