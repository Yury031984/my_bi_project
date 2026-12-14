{{
    config(
        alias='companies',
        materialized='table',
        schema='tumodo',
        engine='MergeTree()',
        order_by='company_id'
    )
}}

SELECT
    company_id,
    company_parent_id,
    company_add_date,
    company_name,
    company_inn,
    company_kpp,
    company_manager,
    company_active,
    company_contract_date,
    company_responsible_manager_id,
    company_mark_to_delete,
    company_handler_manager_id,
    company_point_of_sale_id,
    company_country_id,
    company_currency_id,
    toDateTime64(coalesce(company_update_date, toDateTime('1970-01-01 00:00:00')), 0) AS company_update_date,
    company_attraction_channel_id,
    company_crm_number
FROM mysql({{ var('mysql_3_conn') }}, 'companies', {{ var('mysql_3_auth') }})
