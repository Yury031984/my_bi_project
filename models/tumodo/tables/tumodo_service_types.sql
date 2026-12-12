{{
    config(
        alias='service_types',
        materialized='table',
        schema = 'tumodo',
        engine='ReplacingMergeTree()',
        order_by='service_type_id'
    )
}}

SELECT
    service_type_id,
    service_type_name
    FROM mysql({{ var('mysql_3_conn') }}, 'service_types', {{ var('mysql_3_auth') }})