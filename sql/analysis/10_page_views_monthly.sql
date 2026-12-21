-- Total page views by month of year
-- columns: month, month_name, total_page_views
-- note: Months are pooled across 2020 and 2021, as in the original report.
SELECT
    dt.month,
    dt.month_name,
    sum(f.page_views)::BIGINT AS total_page_views
FROM fact_traffic AS f
JOIN dim_date AS dt ON dt.date_key = f.date_key
GROUP BY dt.month, dt.month_name
ORDER BY dt.month;
