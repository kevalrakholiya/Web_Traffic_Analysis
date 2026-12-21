-- Headline KPIs for the report's summary cards
-- columns: total_sessions, total_page_views, avg_page_views, total_session_hours, avg_session_hours, bounce_rate_pct
-- note: Combines six single-value queries from the original MySQL script.
SELECT
    count(*)                                        AS total_sessions,
    sum(f.page_views)::BIGINT                               AS total_page_views,
    round(avg(f.page_views), 2)                     AS avg_page_views,
    round(sum(f.session_duration_sec) / 3600.0, 2)  AS total_session_hours,
    round(avg(f.session_duration_sec) / 3600.0, 4)  AS avg_session_hours,
    round(100.0 * avg(CASE WHEN f.is_bounce THEN 1 ELSE 0 END), 2)  AS bounce_rate_pct
FROM fact_traffic AS f;
