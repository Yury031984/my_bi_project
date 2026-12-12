{{
    config(
        alias='companies',
        materialized='incremental',
        schema = 'tumodo',
        incremental_strategy='delete+insert',
        unique_key='company_id',
        order_by='company_id',
        on_schema_change='ignore'
    )
}}

{% set watermark = '1970-01-01 00:00:00' %}
{% if is_incremental() %}
    {% set max_ts_query %}
        SELECT coalesce(toString(max(company_update_date)), '1970-01-01 00:00:00')
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_ts_query) %}
    {% if execute and results %}
        {% set watermark = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

WITH source_data AS (
    SELECT
        company_id,
        company_parent_id,
        company_add_date,
        company_name,
        company_inn,
        company_kpp,
        company_manager,
        company_active,
        company_contract_date,
        company_responsible_manager_id,
        company_mark_to_delete,
        company_handler_manager_id,
        company_point_of_sale_id,
        company_country_id,
        company_currency_id,
        toDateTime64(coalesce(company_update_date, toDateTime('1970-01-01 00:00:00')), 0) AS upd_dt,
        company_attraction_channel_id,
        company_crm_number
    FROM mysql({{ var('mysql_3_conn') }}, 'companies', {{ var('mysql_3_auth') }})
    WHERE company_update_date >= '{{ watermark }}'
      AND company_update_date <= now('Europe/Moscow')
)

SELECT
    company_id,
    company_parent_id,
    company_add_date,
    company_name,
    company_inn,
    company_kpp,
    company_manager,
    company_active,
    company_contract_date,
    company_responsible_manager_id,
    company_mark_to_delete,
    company_handler_manager_id,
    company_point_of_sale_id,
    company_country_id,
    company_currency_id,
    upd_dt AS company_update_date,
    company_attraction_channel_id,
    company_crm_number
FROM source_data
QUALIFY row_number() OVER (PARTITION BY company_id ORDER BY upd_dt DESC) = 1
