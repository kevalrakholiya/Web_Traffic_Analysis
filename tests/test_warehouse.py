import csv
import shutil

import duckdb
import pytest

from webtraffic import DataQualityError, build_warehouse, run_quality_checks
from webtraffic.warehouse import DATA_DIR


def _csv_rows(name):
    with open(DATA_DIR / name, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def test_every_csv_row_is_loaded(con):
    expected = {
        "fact_traffic": "Website_Traffic_Data.csv",
        "dim_device": "Device_Lookup.csv",
        "dim_geo": "Geo_Lookup.csv",
        "dim_source": "Source_Lookup.csv",
    }
    for table, name in expected.items():
        assert con.execute(f"SELECT count(*) FROM {table}").fetchone()[0] == len(_csv_rows(name))


def test_all_quality_checks_pass(con):
    assert run_quality_checks(con) == {name: 0 for name in run_quality_checks(con)}


def test_date_dimension_covers_every_day(con):
    first, last, days = con.execute(
        "SELECT min(date_key), max(date_key), count(*) FROM dim_date"
    ).fetchone()
    assert days == (last - first).days + 1


def test_measures_match_source_file(con):
    rows = _csv_rows("Website_Traffic_Data.csv")
    duration, views = con.execute(
        "SELECT sum(session_duration_sec), sum(page_views) FROM fact_traffic"
    ).fetchone()
    assert duration == sum(int(r["Session_Duration(Seconds)"]) for r in rows)
    assert views == sum(int(r["Page_Views_Per_Session"]) for r in rows)


def test_orphan_fact_row_is_rejected(tmp_path):
    data = tmp_path / "data"
    shutil.copytree(DATA_DIR, data)
    with open(data / "Website_Traffic_Data.csv", "a", encoding="utf-8") as f:
        f.write("999999,1/1/2021,1,9999,1,10,1\n")  # device 9999 does not exist
    with pytest.raises(duckdb.ConstraintException):
        build_warehouse(data_dir=data)


def test_negative_duration_fails_quality_checks(tmp_path):
    data = tmp_path / "data"
    shutil.copytree(DATA_DIR, data)
    with open(data / "Website_Traffic_Data.csv", "a", encoding="utf-8") as f:
        f.write("999999,1/1/2021,1,22,20,-5,3\n")
    with pytest.raises(DataQualityError, match="non-negative session duration"):
        build_warehouse(data_dir=data)
