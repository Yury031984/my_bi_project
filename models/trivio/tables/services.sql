{{
    config(
        alias='services',
        materialized='incremental',
        incremental_strategy='delete+insert',
        unique_key='service_id',
        order_by='service_id',
        on_schema_change='ignore'
    )
}}

{% set watermark = '1970-01-01 00:00:00' %}
{% if is_incremental() %}
    {% set max_ts_query %}
        SELECT coalesce(toString(max(service_update_at)), '1970-01-01 00:00:00')
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_ts_query) %}
    {% if execute and results %}
        {% set watermark = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

SELECT
    service_id,
    service_create_at,
    service_update_at,
    service_settlement_date,
    service_order_id,
    service_type,
    service_sub_id,
    service_manager_id,
    service_acceptor_id,
    service_accept,
    service_accept_comment,
    service_base_service_id,
    service_card_transaction_id,
    service_mark_to_delete,
    service_current_status,
    service_provider_order_id,
    service_return_fees_reason,
    service_init_accept,
    service_init_acceptor_comment,
    service_approval_status,
    service_approval_link,
    service_is_trip_ended,
    service_is_arbitrary,
    service_timelimit,
    service_is_expired,
    service_departure_time_zone,
    service_force_approval_reason,
    service_issue_status,
    service_replaced_by_service_id,
    service_paid_otherwise,
    service_payment_flow_type,
    service_payment_flow_acquiring_id
FROM mysql({{ var('mysql_1_conn') }}, 'services', {{ var('mysql_1_auth') }})
{% if is_incremental() %}
WHERE service_update_at >= '{{ watermark }}'
  AND service_update_at <= now('Europe/Moscow')
{% endif %}
QUALIFY row_number() OVER (PARTITION BY service_id ORDER BY service_update_at DESC) = 1