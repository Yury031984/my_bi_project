{{
    config(
        alias='currency_value',
        materialized='incremental',
        schema='tumodo',
        incremental_strategy='delete+insert',
        unique_key='currency_value_id',
        order_by='currency_value_id',
        on_schema_change='ignore'
    )
}}

{% set watermark = '1970-01-01 00:00:00' %}
{% if is_incremental() %}
    {% set max_ts_query %}
        SELECT coalesce(toString(max(currency_value_updated_at)), '1970-01-01 00:00:00')
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_ts_query) %}
    {% if execute and results %}
        {% set watermark = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

WITH source_data AS (
    SELECT
        currency_value_id,
        currency_value_currency_id,
        currency_value_from_currency_id,
        currency_value_to_currency_id,
        currency_value_amount,
        currency_value_created_at,
        currency_value_updated_at,
        currency_value_currency_source_id
    FROM mysql({{ var('mysql_3_conn') }}, 'currency_value', {{ var('mysql_3_auth') }})
    WHERE currency_value_updated_at >= '{{ watermark }}'
      AND currency_value_updated_at <= now('Europe/Moscow')
)

SELECT
    currency_value_id,
    currency_value_currency_id,
    currency_value_from_currency_id,
    currency_value_to_currency_id,
    currency_value_amount,
    currency_value_created_at,
    currency_value_updated_at,
    currency_value_currency_source_id
FROM source_data
QUALIFY row_number() OVER (PARTITION BY currency_value_id ORDER BY currency_value_updated_at DESC) = 1
