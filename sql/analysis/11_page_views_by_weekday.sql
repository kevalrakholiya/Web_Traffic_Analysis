-- Total page views by day of week
-- columns: day_of_week, day_name, total_page_views
SELECT
    dt.day_of_week,
    dt.day_name,
    sum(f.page_views)::BIGINT AS total_page_views
FROM fact_traffic AS f
JOIN dim_date AS dt ON dt.date_key = f.date_key
GROUP BY dt.day_of_week, dt.day_name
ORDER BY dt.day_of_week;
