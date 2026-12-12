{{
    config(
        alias='hotels_services',
        materialized='incremental',
        schema = 'tumodo',
        incremental_strategy='delete+insert',
        unique_key='hotel_service_id',
        order_by='hotel_service_id',
        on_schema_change='ignore'
    )
}}

{% set watermark = '1970-01-01 00:00:00' %}
{% if is_incremental() %}
    {% set max_ts_query %}
        SELECT coalesce(toString(max(hotel_service_date)), '1970-01-01 00:00:00')
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_ts_query) %}
    {% if execute and results %}
        {% set watermark = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

WITH source_data AS (
    SELECT
        hotel_service_id,
        hotel_service_account_id,
        toDateTime64(coalesce(hotel_service_date, toDateTime('1970-01-01 00:00:00')), 0) AS svc_dt,
        hotel_service_order_id,
        hotel_service_hotel_id,
        coalesce(hotel_service_serviceorder_id, '') AS hotel_service_serviceorder_id,
        coalesce(hotel_service_serviceaccommodation_id, '') AS hotel_service_serviceaccommodation_id,
        coalesce(hotel_service_room_name, '') AS hotel_service_room_name,
        hotel_service_room_provider,
        hotel_service_contract_id
    FROM mysql({{ var('mysql_3_conn') }}, 'hotels_services', {{ var('mysql_3_auth') }})
    WHERE hotel_service_date >= '{{ watermark }}'
      AND hotel_service_date <= now('Europe/Moscow')
)

SELECT
    hotel_service_id,
    hotel_service_account_id,
    svc_dt AS hotel_service_date,
    hotel_service_order_id,
    hotel_service_hotel_id,
    hotel_service_serviceorder_id,
    hotel_service_serviceaccommodation_id,
    hotel_service_room_name,
    hotel_service_room_provider,
    hotel_service_contract_id
FROM source_data
QUALIFY row_number() OVER (PARTITION BY hotel_service_id ORDER BY svc_dt DESC) = 1