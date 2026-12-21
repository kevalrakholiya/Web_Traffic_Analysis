import pytest

from webtraffic import analysis_queries

QUERIES = analysis_queries()


def test_queries_are_discovered():
    assert len(QUERIES) >= 20


@pytest.mark.parametrize("query", QUERIES, ids=lambda q: q.name)
def test_query_runs_and_matches_declared_columns(con, query):
    result = con.execute(query.sql)
    columns = [d[0] for d in result.description]
    rows = result.fetchall()
    assert columns == query.columns
    assert rows, f"{query.name} returned no rows"


@pytest.mark.parametrize("query", QUERIES, ids=lambda q: q.name)
def test_rates_and_shares_are_percentages(con, query):
    df = con.execute(query.sql).df()
    for col in df.columns:
        if col.endswith("_pct"):
            assert df[col].between(0, 100).all(), f"{query.name}.{col} out of range"


def _run(con, name):
    query = next(q for q in QUERIES if q.name == name)
    return con.execute(query.sql).df()


def test_kpis_agree_with_fact_table(con):
    kpi = _run(con, "01_kpi_overview").iloc[0]
    sessions, bounces = con.execute(
        "SELECT count(*), count(*) FILTER (WHERE page_views = 1) FROM fact_traffic"
    ).fetchone()
    assert kpi.total_sessions == sessions
    assert kpi.bounce_rate_pct == pytest.approx(round(100 * bounces / sessions, 2))


@pytest.mark.parametrize(
    "name", ["12_session_duration_share_by_region", "13_page_views_share_by_region"]
)
def test_region_shares_sum_to_100(con, name):
    df = _run(con, name)
    assert df.iloc[:, 1].sum() == pytest.approx(100, abs=0.05)


@pytest.mark.parametrize(
    "name",
    [
        "02_bounce_rate_by_device_type",
        "05_bounce_rate_by_source_type",
        "14_bounce_rate_by_region",
    ],
)
def test_breakdowns_cover_every_session(con, name):
    total = con.execute("SELECT count(*) FROM fact_traffic").fetchone()[0]
    assert _run(con, name).sessions.sum() == total


def test_quarterly_trend_reconciles_with_totals(con):
    trend = _run(con, "21_quarterly_trend")
    kpi = _run(con, "01_kpi_overview").iloc[0]
    assert trend.sessions.sum() == kpi.total_sessions
    assert trend.total_page_views.sum() == kpi.total_page_views
