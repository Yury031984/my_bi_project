{{
    config(
        alias='hotels_services',
        materialized='table',
        engine='MergeTree()',
        order_by='hotel_service_id'
    )
}}

    SELECT
        hotel_service_id,
        hotel_service_account_id,
        hotel_service_date,
        hotel_service_order_id,
        hotel_service_hotel_id,
        hotel_service_serviceorder_id,
        hotel_service_serviceaccommodation_id,
        hotel_service_room_name,
        hotel_service_room_provider,
        hotel_service_contract_id
    FROM mysql({{ var('mysql_1_conn') }}, 'hotels_services', {{ var('mysql_1_auth') }})