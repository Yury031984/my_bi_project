{{
    config(
        alias='avia_margin',
        materialized='table',
        engine='MergeTree()',
        order_by='avia_margin_id'
    )
}}

    SELECT
        avia_margin_id,
        avia_margin_pos_id,
        avia_margin_company_id,
        avia_margin_account_id,
        avia_margin_airline_id,
        avia_margin_fare_class,
        avia_margin_is_corporate,
        avia_margin_markup,
        avia_margin_currency_id,
        avia_margin_type,
        avia_margin_created_at,
        avia_margin_updated_at,
        avia_margin_mark_to_delete,
        avia_margin_benchmark_account_id,
        avia_margin_benchmark_markup
    FROM mysql({{ var('mysql_1_conn') }}, 'avia_margin', {{ var('mysql_1_auth') }})