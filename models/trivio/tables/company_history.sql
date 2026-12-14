{{
    config(
        alias='company_history',
        materialized='table',
        engine='MergeTree()',
        order_by='company_history_id'
    )
}}

SELECT
    company_history_id,
    company_history_user_id,
    company_history_company_id,
    company_history_date,
    company_history_description
FROM mysql({{ var('mysql_1_conn') }}, 'company_history', {{ var('mysql_1_auth') }})