{{
    config(
        alias='avia_service_brand_data',
        materialized='incremental',
        incremental_strategy='delete+insert',
        unique_key='avia_service_brand_data_id',
        order_by='avia_service_brand_data_id',
        on_schema_change='ignore'
    )
}}

{% set watermark = '1970-01-01 00:00:00' %}
{% if is_incremental() %}
    {% set max_ts_query %}
        SELECT coalesce(toString(max(avia_service_brand_data_updated_at)- INTERVAL 3 DAY), '1970-01-01 00:00:00')
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_ts_query) %}
    {% if execute and results %}
        {% set watermark = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

SELECT
    avia_service_brand_data_id,
    avia_service_brand_data_service_id,
    avia_service_brand_data_locale_id,
    avia_service_brand_data_info,
    toDateTime64(avia_service_brand_data_created_at, 0) AS avia_service_brand_data_created_at,
    toDateTime64(avia_service_brand_data_updated_at, 0) AS avia_service_brand_data_updated_at

FROM mysql({{ var('mysql_1_conn') }}, 'avia_service_brand_data', {{ var('mysql_1_auth') }})
{% if is_incremental() %}
WHERE avia_service_brand_data_updated_at >= '{{ watermark }}'
  AND avia_service_brand_data_updated_at <= now('Europe/Moscow') AND avia_service_brand_data_created_at >= '2024-01-01'
{% endif %}
QUALIFY row_number() OVER (PARTITION BY avia_service_brand_data_id ORDER BY avia_service_brand_data_updated_at DESC) = 1