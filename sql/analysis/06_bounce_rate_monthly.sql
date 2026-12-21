-- Bounce rate by month of year
-- columns: month, month_name, bounce_rate_pct
-- note: Months are pooled across 2020 and 2021, as in the original report.
SELECT
    dt.month,
    dt.month_name,
    round(100.0 * avg(CASE WHEN f.is_bounce THEN 1 ELSE 0 END), 2) AS bounce_rate_pct
FROM fact_traffic AS f
JOIN dim_date AS dt ON dt.date_key = f.date_key
GROUP BY dt.month, dt.month_name
ORDER BY dt.month;
