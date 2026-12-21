-- Quarterly trend of the headline KPIs
-- columns: year, quarter, sessions, total_session_hours, avg_session_hours, total_page_views, bounce_rate_pct
-- note: Combines the four overall-trend queries from the original MySQL script.
SELECT
    dt.year,
    dt.quarter,
    count(*)                                        AS sessions,
    round(sum(f.session_duration_sec) / 3600.0, 2)  AS total_session_hours,
    round(avg(f.session_duration_sec) / 3600.0, 4)  AS avg_session_hours,
    sum(f.page_views)::BIGINT                               AS total_page_views,
    round(100.0 * avg(CASE WHEN f.is_bounce THEN 1 ELSE 0 END), 2)                                        AS bounce_rate_pct
FROM fact_traffic AS f
JOIN dim_date AS dt ON dt.date_key = f.date_key
GROUP BY dt.year, dt.quarter
ORDER BY dt.year, dt.quarter;
