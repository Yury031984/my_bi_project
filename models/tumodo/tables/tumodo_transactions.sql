{{
    config(
        alias='transactions',
        materialized='incremental',
        schema='tumodo',
        incremental_strategy='delete+insert',
        unique_key='transaction_id',
        order_by='transaction_id',
        on_schema_change='ignore'
    )
}}

{% set watermark = '1970-01-01 00:00:00' %}
{% if is_incremental() %}
    {% set max_ts_query %}
        SELECT coalesce(
            toString(max(transaction_updated_at) - INTERVAL 3 DAY),
            '1970-01-01 00:00:00'
        )
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_ts_query) %}
    {% if execute and results %}
        {% set watermark = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

WITH source_data AS (
    SELECT
        transaction_id,
        transaction_account_id,
        transaction_company_id,
        transaction_user_id,
        if(
            transaction_date IS NULL OR toYear(transaction_date) < 1970,
            NULL,
            toDateTime64(transaction_date, 0)
        ) AS transaction_date,
        transaction_type,
        transaction_status,
        transaction_description,
        transaction_provider,
        transaction_provider_id,
        transaction_passenger_uid,
        transaction_order_id,
        transaction_service_id,
        transaction_service_sub_id,
        transaction_ticket_number,
        transaction_net_total,
        transaction_fare,
        transaction_taxes,
        transaction_sell_total,
        transaction_fee,
        transaction_return_fee,
        transaction_tax_fee,
        transaction_penalty,
        transaction_provider_fee,
        transaction_mark_to_delete,
        if(
            transaction_service_start_date IS NULL OR toYear(transaction_service_start_date) < 1970,
            toDateTime64(0, 0),
            toDateTime64(transaction_service_start_date, 0)
        ) AS transaction_service_start_date,
        if(
            transaction_service_end_date IS NULL OR toYear(transaction_service_end_date) < 1970,
            toDateTime64(0, 0),
            toDateTime64(transaction_service_end_date, 0)
        ) AS transaction_service_end_date,
        transaction_markup,
        transaction_return_markup,
        transaction_summ,
        transaction_ext_vat_10,
        transaction_ext_vat_18,
        transaction_ext_vat_19,
        transaction_ext_vat_22,
        transaction_ext_vat_origin,
        transaction_vat_18,
        transaction_vat_19,
        transaction_vat_22,
        transaction_ext_vat_12,
        transaction_ext_vat_16,
        transaction_vat_12,
        transaction_vat_16,
        transaction_ext_vat_5,
        transaction_ext_vat_7,
        transaction_ext_vat_15,
        transaction_organization_prefix,
        transaction_original_currency_id,
        transaction_net_total_origin,
        toDateTime64(coalesce(transaction_updated_at, toDateTime('1970-01-01 00:00:00')), 0) AS upd_at

    FROM mysql({{ var('mysql_3_conn') }}, 'transactions', {{ var('mysql_3_auth') }})
    WHERE transaction_updated_at >= '{{ watermark }}'
      AND transaction_updated_at <= now('Asia/Dubai')
      AND (transaction_date IS NULL OR transaction_date <= now('Asia/Dubai'))
)

    SELECT
        transaction_id,
        transaction_account_id,
        transaction_company_id,
        transaction_user_id,
        transaction_date,
        transaction_type,
        transaction_status,
        transaction_description,
        transaction_provider,
        transaction_provider_id,
        transaction_passenger_uid,
        transaction_order_id,
        transaction_service_id,
        transaction_service_sub_id,
        transaction_ticket_number,
        transaction_net_total,
        transaction_fare,
        transaction_taxes,
        transaction_sell_total,
        transaction_fee,
        transaction_return_fee,
        transaction_tax_fee,
        transaction_penalty,
        transaction_provider_fee,
        transaction_mark_to_delete,
        transaction_service_start_date,
        transaction_service_end_date,
        transaction_markup,
        transaction_return_markup,
        transaction_summ,
        transaction_ext_vat_10,
        transaction_ext_vat_18,
        transaction_ext_vat_19,
        transaction_ext_vat_22,
        transaction_ext_vat_origin,
        transaction_vat_18,
        transaction_vat_19,
        transaction_vat_22,
        transaction_ext_vat_12,
        transaction_ext_vat_16,
        transaction_vat_12,
        transaction_vat_16,
        transaction_ext_vat_5,
        transaction_ext_vat_7,
        transaction_ext_vat_15,
        transaction_organization_prefix,
        transaction_original_currency_id,
        transaction_net_total_origin,
        upd_at AS transaction_updated_at
    FROM source_data
    QUALIFY row_number() OVER (PARTITION BY transaction_id ORDER BY upd_at DESC) = 1
