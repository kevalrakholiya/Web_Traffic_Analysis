"""Build and query the website-traffic star schema in DuckDB."""

from webtraffic.warehouse import (
    DataQualityError,
    analysis_queries,
    build_warehouse,
    run_quality_checks,
)

__all__ = ["DataQualityError", "analysis_queries", "build_warehouse", "run_quality_checks"]
