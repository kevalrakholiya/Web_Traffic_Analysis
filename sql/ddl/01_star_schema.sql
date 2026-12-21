-- Star schema for website traffic analytics (DuckDB).
--
--   dim_date ─┐
--   dim_source ─┤
--   dim_device ─┼── fact_traffic (one row per session)
--   dim_geo ────┘
--
-- Foreign keys are enforced by DuckDB on insert, so a session that points at
-- an unknown device, location or source fails the build.

CREATE TABLE dim_date (
    date_key      DATE PRIMARY KEY,
    year          INTEGER  NOT NULL,
    quarter       INTEGER  NOT NULL,
    month         INTEGER  NOT NULL,
    month_name    VARCHAR  NOT NULL,
    day_of_week   INTEGER  NOT NULL,  -- ISO: 1 = Monday ... 7 = Sunday
    day_name      VARCHAR  NOT NULL,
    is_weekend    BOOLEAN  NOT NULL
);

CREATE TABLE dim_source (
    source_key       INTEGER PRIMARY KEY,
    source_name      VARCHAR NOT NULL,
    source_type      VARCHAR NOT NULL,   -- Organic, Paid, Social, Email, Referral ...
    source_campaign  VARCHAR
);

CREATE TABLE dim_device (
    device_key       INTEGER PRIMARY KEY,
    device_name      VARCHAR NOT NULL,
    device_type      VARCHAR NOT NULL,   -- Desktop, Laptop, Mobile, Tablet
    content_segment  VARCHAR,
    device_browser   VARCHAR
);

CREATE TABLE dim_geo (
    location_key      INTEGER PRIMARY KEY,
    location_name     VARCHAR NOT NULL,
    location_country  VARCHAR NOT NULL,
    location_region   VARCHAR NOT NULL,
    location_city     VARCHAR NOT NULL
);

CREATE TABLE fact_traffic (
    session_id            INTEGER PRIMARY KEY,
    date_key              DATE    NOT NULL REFERENCES dim_date (date_key),
    source_key            INTEGER NOT NULL REFERENCES dim_source (source_key),
    device_key            INTEGER NOT NULL REFERENCES dim_device (device_key),
    location_key          INTEGER NOT NULL REFERENCES dim_geo (location_key),
    session_duration_sec  INTEGER NOT NULL,
    page_views            INTEGER NOT NULL,
    -- A bounce is a single-page session (same rule as the Power BI report).
    is_bounce             BOOLEAN NOT NULL
);
