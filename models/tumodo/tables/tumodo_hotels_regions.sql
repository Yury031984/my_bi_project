{{
    config(
        alias='hotels_regions',
        materialized='incremental',
        schema='tumodo',
        incremental_strategy='delete+insert',
        unique_key='hotel_region_id_new',
        order_by='hotel_region_id_new',
        on_schema_change='ignore'
    )
}}

{% set watermark = '1970-01-01 00:00:00' %}
{% if is_incremental() %}
    {% set max_ts_query %}
        SELECT coalesce(toString(max(hotel_region_updated_at)), '1970-01-01 00:00:00')
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_ts_query) %}
    {% if execute and results %}
        {% set watermark = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

WITH source_data AS (
    SELECT
        hotel_region_id,
        hotel_region_id_new,
        hotel_region_parent_id,
        hotel_region_type,
        hotel_region_image,
        hotel_region_country_code,
        hotel_region_country_ru,
        hotel_region_country_en,
        hotel_region_name_ru,
        hotel_region_name_en,
        hotel_region_center_lat,
        hotel_region_center_long,
        hotel_region_sub_type,
        hotel_region_timezone,
        hotel_region_created_at,
        hotel_region_updated_at,
        hotel_region_state_code
    FROM mysql({{ var('mysql_4_conn') }}, 'hotels_regions', {{ var('mysql_4_auth') }})
    WHERE hotel_region_updated_at >= '{{ watermark }}'
)

SELECT
    hotel_region_id,
    hotel_region_id_new,
    hotel_region_parent_id,
    hotel_region_type,
    hotel_region_image,
    hotel_region_country_code,
    hotel_region_country_ru,
    hotel_region_country_en,
    hotel_region_name_ru,
    hotel_region_name_en,
    hotel_region_center_lat,
    hotel_region_center_long,
    hotel_region_sub_type,
    hotel_region_timezone,
    hotel_region_created_at,
    hotel_region_updated_at,
    hotel_region_state_code
FROM source_data
QUALIFY row_number() OVER (PARTITION BY hotel_region_id_new ORDER BY hotel_region_updated_at DESC) = 1
