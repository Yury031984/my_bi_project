{{
    config(
        alias='avia_services',
        materialized='incremental',
        incremental_strategy='append',
        engine='MergeTree()',
        order_by='avia_service_id'
    )
}}


{% set last_id = 0 %}
{% if is_incremental() %}
    {% set max_id_query %}
        SELECT coalesce(max(avia_service_id), 0)
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_id_query) %}
    {% if execute and results %}
        {% set last_id = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

SELECT
    avia_service_id,
    toDateTime64(avia_service_date, 0) AS avia_service_date,
    avia_service_order_id,
    avia_service_variant_id,
    avia_service_route,
    avia_service_gds,
    avia_service_ticket_pcc,
    avia_service_book_pcc,
    avia_service_country_code,
    avia_service_stock,
    avia_service_pnr,
    avia_service_booking_code,
    avia_service_provider_order_id,
    avia_service_auth_code,
    avia_service_class,
    avia_service_totalcost,
    avia_service_reprice_amount,
    avia_service_clean_total_price,
    avia_service_ticketfare,
    avia_service_tickettax,
    avia_service_penalty,
    avia_service_fee,
    avia_service_return_fee,
    avia_service_markup,
    avia_service_markup_return,
    avia_service_provider_fee,
    avia_service_reason,
    avia_service_minimal_tarif,
    avia_service_lock_reason,
    avia_service_timelimit_notified,
    avia_service_trip_notified,
    avia_service_fee_id,
    avia_service_markup_id,
    avia_service_aviashift,
    avia_service_aviashift_manager,
    avia_service_aviashift_net_total,
    avia_service_variants,
    avia_service_is_arbitrary,
    avia_service_comment,
    avia_service_account_code,
    avia_service_exchange_reason,
    avia_service_expired_id,
    avia_service_map_order_id,
    avia_service_map_order_amount,
    avia_service_map_order_auth_code,
    avia_service_map_order_status,
    avia_service_timelimit_notified_by_time,
    avia_service_forced_exchange,
    avia_service_show_cancel_amount,
    avia_service_voucher_discount,
    avia_service_min_search_price,
    avia_service_max_search_price,
    avia_service_forced_return,
    avia_service_is_charter,
    avia_service_void_time_limit,
    avia_service_is_partial_refund,
    avia_service_seat_selection_is_allowed,
    avia_service_ancillary_selection_is_allowed

FROM mysql({{ var('mysql_1_conn') }}, 'avia_services', {{ var('mysql_1_auth') }})
WHERE avia_service_id > {{ last_id }}
  AND avia_service_date <= now('Europe/Moscow')