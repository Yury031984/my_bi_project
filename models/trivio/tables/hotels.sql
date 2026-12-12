{{
    config(
        alias='hotels',
        materialized='incremental',
        incremental_strategy='delete+insert',
        unique_key='hotel_id',
        order_by='hotel_id',
        on_schema_change='ignore'
    )
}}

{% set watermark = '1970-01-01 00:00:00' %}
{% if is_incremental() %}
    {% set max_ts_query %}
        SELECT coalesce(toString(max(hotel_updated_at)), '1970-01-01 00:00:00')
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_ts_query) %}
    {% if execute and results %}
        {% set watermark = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

SELECT
    hotel_id,
    hotel_region_id,
    hotel_country_code,
    hotel_city,
    hotel_star_rating,
    hotel_travel_line_id,
    hotel_name,
    hotel_country,
    hotel_mark_to_delete,
    hotel_created_at,
    hotel_updated_at
FROM mysql({{ var('mysql_2_conn') }}, 'hotels', {{ var('mysql_2_auth') }})
{% if is_incremental() %}
WHERE hotel_updated_at >= '{{ watermark }}'
  AND hotel_updated_at <= now('Europe/Moscow')
{% endif %}
QUALIFY row_number() OVER (PARTITION BY hotel_id ORDER BY hotel_updated_at DESC)