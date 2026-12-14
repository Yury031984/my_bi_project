{{
    config(
        alias='users',
        materialized='table',
        schema='tumodo',
        engine='MergeTree()',
        order_by='user_id'
    )
}}

SELECT
    user_id,
    user_company_id,
    user_country_id,
    user_email,
    user_first_name,
    user_middle_name,
    user_last_name,
    user_phone,
    user_is_coordinator,
    user_is_main_coordinator,
    toDateTime64(coalesce(user_add_date, toDateTime('1970-01-01 00:00:00')), 0) AS user_add_date,
    user_active,
    user_position,
    user_is_manager,
    user_is_main_manager,
    user_mark_to_delete,
    user_is_vip,
    user_is_megavip
FROM mysql({{ var('mysql_3_conn') }}, 'users', {{ var('mysql_3_auth') }})
