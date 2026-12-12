{{
    config(
        alias='company_history',
        materialized='incremental',
        schema='tumodo',
        incremental_strategy='delete+insert',
        unique_key='company_history_id',
        order_by='company_history_id',
        on_schema_change='ignore'
    )
}}

{% set watermark = '1970-01-01 00:00:00' %}
{% if is_incremental() %}
    {% set max_ts_query %}
        SELECT coalesce(toString(max(company_history_date)), '1970-01-01 00:00:00')
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_ts_query) %}
    {% if execute and results %}
        {% set watermark = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

WITH source_data AS (
    SELECT
        company_history_id,
        company_history_company_id,
        company_history_date,
        company_history_user_id,
        company_history_operation,
        company_history_ip,
        company_history_description,
        company_history_changes
    FROM mysql({{ var('mysql_3_conn') }}, 'company_history', {{ var('mysql_3_auth') }})
    WHERE company_history_date >= '{{ watermark }}'
)

SELECT
    company_history_id,
    company_history_company_id,
    company_history_date,
    company_history_user_id,
    company_history_operation,
    company_history_ip,
    company_history_description,
    company_history_changes
FROM source_data
QUALIFY row_number() OVER (PARTITION BY company_history_id ORDER BY company_history_date DESC) = 1
