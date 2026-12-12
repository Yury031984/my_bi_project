{{
    config(
        alias='users',
        materialized='incremental',
        schema='tumodo',
        incremental_strategy='delete+insert',
        unique_key='user_id',
        order_by='user_id',
        on_schema_change='ignore'
    )
}}

{% set watermark = '1970-01-01 00:00:00' %}
{% if is_incremental() %}
    {% set max_ts_query %}
        SELECT coalesce(toString(max(user_add_date)), '1970-01-01 00:00:00')
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_ts_query) %}
    {% if execute and results %}
        {% set watermark = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

WITH source_data AS (
    SELECT
        user_id,
        user_company_id,
        user_country_id,
        user_email,
        user_first_name,
        user_middle_name,
        user_last_name,
        user_phone,
        user_is_coordinator,
        user_is_main_coordinator,
        toDateTime64(coalesce(user_add_date, toDateTime('1970-01-01 00:00:00')), 0) AS add_dt,
        user_active,
        user_position,
        user_is_manager,
        user_is_main_manager,
        user_mark_to_delete,
        user_is_vip,
        user_is_megavip
    FROM mysql({{ var('mysql_3_conn') }}, 'users', {{ var('mysql_3_auth') }})
    WHERE user_add_date >= '{{ watermark }}'
      AND user_add_date <= now('Europe/Moscow')
)

SELECT
    user_id,
    user_company_id,
    user_country_id,
    user_email,
    user_first_name,
    user_middle_name,
    user_last_name,
    user_phone,
    user_is_coordinator,
    user_is_main_coordinator,
    add_dt AS user_add_date,
    user_active,
    user_position,
    user_is_manager,
    user_is_main_manager,
    user_mark_to_delete,
    user_is_vip,
    user_is_megavip
FROM source_data
QUALIFY row_number() OVER (PARTITION BY user_id ORDER BY add_dt DESC) = 1
