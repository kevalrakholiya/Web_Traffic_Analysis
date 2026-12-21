"""Command line: python -m webtraffic {build,check,report}."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

from webtraffic.warehouse import (
    ROOT,
    DataQualityError,
    analysis_queries,
    build_warehouse,
    run_quality_checks,
)

DEFAULT_DB = ROOT / "build" / "web_traffic.duckdb"


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="webtraffic", description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)

    p_build = sub.add_parser("build", help="build the DuckDB star schema from data/*.csv")
    p_build.add_argument("--db", type=Path, default=DEFAULT_DB)

    p_report = sub.add_parser("report", help="run every query in sql/analysis")
    p_report.add_argument("--db", type=Path, default=DEFAULT_DB)
    p_report.add_argument("--export", type=Path, help="write one CSV per query here")

    args = parser.parse_args(argv)

    if args.command == "build":
        args.db.parent.mkdir(parents=True, exist_ok=True)
        try:
            con = build_warehouse(args.db, check=False)
            results = run_quality_checks(con)
        except Exception as exc:  # surface load errors (e.g. FK violations) cleanly
            print(f"build failed: {exc}", file=sys.stderr)
            return 1
        for table in ("dim_date", "dim_source", "dim_device", "dim_geo", "fact_traffic"):
            n = con.execute(f"SELECT count(*) FROM {table}").fetchone()[0]
            print(f"  {table:<14} {n:>6} rows")
        print("data quality:")
        for name, bad in results.items():
            print(
                f"  [{'PASS' if bad == 0 else 'FAIL'}] {name}" + (f" ({bad} rows)" if bad else "")
            )
        con.close()
        if any(results.values()):
            print(f"build failed: {DataQualityError.__name__}", file=sys.stderr)
            return 1
        print(f"wrote {args.db}")
        return 0

    import duckdb

    if not args.db.exists():
        print(f"{args.db} not found; run `python -m webtraffic build` first", file=sys.stderr)
        return 1
    con = duckdb.connect(str(args.db), read_only=True)
    if args.export:
        args.export.mkdir(parents=True, exist_ok=True)
    for q in analysis_queries():
        df = con.execute(q.sql).df()
        print(f"\n== {q.name}: {q.title}\n{df.to_string(index=False)}")
        if args.export:
            df.to_csv(args.export / f"{q.name}.csv", index=False)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
