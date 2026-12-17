{{
    config(
        alias='transactions',
        materialized='incremental',
        incremental_strategy='delete+insert',
        unique_key='transaction_id',
        partition_by='toYYYYMM(transaction_date)',
        order_by='transaction_id',
        on_schema_change='ignore'
    )
}}

{% set watermark = '1970-01-01 00:00:00' %}
{% if is_incremental() %}
    {% set max_ts_query %}
        SELECT coalesce(
            toString(max(transaction_updated_at) - INTERVAL 7 DAY)
        )
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_ts_query) %}
    {% if execute and results %}
        {% set watermark = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

SELECT
    transaction_id,
    transaction_account_id,
    transaction_company_id,
    transaction_user_id,
    toDateTime64(transaction_date, 0) AS transaction_date,
    transaction_type,
    transaction_status,
    transaction_is_exchange,
    transaction_description,
    transaction_provider,
    transaction_provider_id,
    transaction_passenger_id,
    transaction_passenger_uid,
    transaction_order_id,
    transaction_service_id,
    transaction_service_sub_id,
    transaction_ticket_number,
    transaction_ticket_id,
    transaction_emd_number,
    transaction_net_total,
    transaction_fare,
    transaction_taxes,
    transaction_sell_total,
    transaction_sell_total_without_vat,
    transaction_fee,
    transaction_return_fee,
    transaction_tax_fee,
    transaction_penalty,
    transaction_commission_type,
    transaction_commission_value,
    transaction_commission_rub_value,
    transaction_provider_fee,
    transaction_mark_to_delete,
    transaction_contract_owner_client,
    transaction_contract_owner_provider,
    transaction_subagent_id,
    transaction_subagent_fee,
    transaction_subagent_return_fee,

    if(
        transaction_service_start_date IS NULL OR toYear(transaction_service_start_date) < 1970,
        NULL,
        toDateTime64(transaction_service_start_date, 0)
    ) AS transaction_service_start_date,

    if(
        transaction_service_end_date IS NULL OR toYear(transaction_service_end_date) < 1970,
        NULL,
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
    transaction_net_total_full,
    transaction_invoice_id,

    if(
        toYear(transaction_invoice_date) < 1970,
        NULL,
        toDateTime64(transaction_invoice_date, 0)
    ) AS transaction_invoice_date,

    transaction_act_id,

    if(
        toYear(transaction_act_date) < 1970,
        NULL,
        toDateTime64(transaction_act_date, 0)
    ) AS transaction_act_date,

    transaction_parent_id,
    transaction_provider_paid_summ,
    transaction_agent_paid_summ,
    transaction_sub_type,
    transaction_organization_prefix,
    transactions_non_refundable_fare,
    transactions_non_refundable_taxes,
    transaction_original_currency_id,
    transaction_net_total_origin,
    transaction_voucher_discount,
    transaction_agreement_id,
    transaction_delta,
    transaction_payment_type,
    transaction_service_payment_flow_type,
    transaction_service_payment_flow_acquiring_id,
    transaction_service_payment_flow_amount,
    transaction_payment_id,
    transaction_acquiring_id,
    transaction_currency_rate,
    transaction_currency_markup,
    toDateTime64(coalesce(transaction_updated_at, toDateTime('1970-01-01 00:00:00')), 0) AS transaction_updated_at,
    transaction_is_pos_reseller,
    transaction_base_transaction_id

FROM mysql({{ var('mysql_1_conn') }}, 'transactions', {{ var('mysql_1_auth') }})
{% if is_incremental() %}
WHERE transaction_updated_at >= '{{ watermark }}'
  AND transaction_updated_at <= now('Europe/Moscow')
{% endif %}
QUALIFY row_number() OVER (PARTITION BY transaction_id ORDER BY transaction_updated_at DESC) = 1