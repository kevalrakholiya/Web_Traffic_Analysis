-- Load the star schema from the raw CSV extracts in {data_dir}.
-- Dimensions load first so the fact table's foreign keys resolve.

INSERT INTO dim_source
SELECT Source_Key, Source_Name, Source_Type, Source_Campaign
FROM read_csv('{data_dir}/Source_Lookup.csv', header = true, columns = {
    'Source_Key': 'INTEGER', 'Source_Name': 'VARCHAR',
    'Source_Type': 'VARCHAR', 'Source_Campaign': 'VARCHAR'});

INSERT INTO dim_device
SELECT Device_Key, Device_Name, Device_Type, Content_Segment, Device_Browser
FROM read_csv('{data_dir}/Device_Lookup.csv', header = true, columns = {
    'Device_Key': 'INTEGER', 'Device_Name': 'VARCHAR', 'Device_Type': 'VARCHAR',
    'Content_Segment': 'VARCHAR', 'Device_Browser': 'VARCHAR'});

INSERT INTO dim_geo
SELECT Location_Key, Location_Name, Location_Country, Location_Region, Location_City
FROM read_csv('{data_dir}/Geo_Lookup.csv', header = true, columns = {
    'Location_Key': 'INTEGER', 'Location_Name': 'VARCHAR', 'Location_Country': 'VARCHAR',
    'Location_Region': 'VARCHAR', 'Location_City': 'VARCHAR'});

CREATE TEMP TABLE stg_traffic AS
SELECT
    Session_Id                                   AS session_id,
    strptime(Date_Key, '%m/%d/%Y')::DATE         AS date_key,
    Source_Key                                   AS source_key,
    Device_Key                                   AS device_key,
    Location_Key                                 AS location_key,
    "Session_Duration(Seconds)"                  AS session_duration_sec,
    Page_Views_Per_Session                       AS page_views
FROM read_csv('{data_dir}/Website_Traffic_Data.csv', header = true, columns = {
    'Session_Id': 'INTEGER', 'Date_Key': 'VARCHAR', 'Source_Key': 'INTEGER',
    'Device_Key': 'INTEGER', 'Location_Key': 'INTEGER',
    'Session_Duration(Seconds)': 'INTEGER', 'Page_Views_Per_Session': 'INTEGER'});

-- Calendar dimension: every day between the first and last session.
INSERT INTO dim_date
SELECT
    d::DATE,
    year(d), quarter(d), month(d), monthname(d),
    isodow(d), dayname(d), isodow(d) >= 6
FROM range(
    (SELECT min(date_key) FROM stg_traffic)::TIMESTAMP,
    (SELECT max(date_key) FROM stg_traffic)::TIMESTAMP + INTERVAL 1 DAY,
    INTERVAL 1 DAY) AS t(d);

INSERT INTO fact_traffic
SELECT
    session_id, date_key, source_key, device_key, location_key,
    session_duration_sec, page_views, page_views < 2
FROM stg_traffic;

DROP TABLE stg_traffic;
