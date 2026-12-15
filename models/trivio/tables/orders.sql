{{
    config(
        alias='orders',
        materialized='incremental',
        incremental_strategy='delete+insert',
        unique_key='order_id',
        order_by='order_id',
        on_schema_change='ignore'
    )
}}

{% set watermark = '1970-01-01 00:00:00' %}
{% if is_incremental() %}
    {% set max_ts_query %}
        SELECT coalesce(toString(max(order_update) - INTERVAL 3 DAY), '1970-01-01 00:00:00')
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_ts_query) %}
    {% if execute and results %}
        {% set watermark = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

SELECT
    order_id,
    order_company_id,
    order_contact_person_string,
    order_type,
    toDateTime64(order_date, 0) AS order_date,
    toDateTime64(order_update, 0) AS order_update

FROM mysql({{ var('mysql_1_conn') }}, 'orders', {{ var('mysql_1_auth') }})
{% if is_incremental() %}
WHERE order_update >= '{{ watermark }}'
  AND order_update <= now('Europe/Moscow')
{% endif %}
QUALIFY row_number() OVER (PARTITION BY order_id ORDER BY order_update DESC) = 1