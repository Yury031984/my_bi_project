{{
    config(
        alias='service_types',
        materialized='table',
        engine='MergeTree()',
        order_by='service_type_id'
    )
}}

SELECT
    service_type_id,
    service_type_name
FROM mysql({{ var('mysql_1_conn') }}, 'service_types', {{ var('mysql_1_auth') }})