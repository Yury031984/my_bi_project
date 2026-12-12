{{
    config(
        alias='provider_hotels',
        materialized='table',
        engine='MergeTree()',
        order_by='provider_hotel_id'
    )
}}

SELECT
    assumeNotNull(provider_hotel_id) AS provider_hotel_id,
    provider_hotel_provider_id,
    provider_hotel_hotel_id
FROM mysql({{ var('mysql_1_conn') }}, 'provider_hotels', {{ var('mysql_1_auth') }})
