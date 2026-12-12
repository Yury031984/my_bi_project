{{
    config(
        alias='currency',
        materialized='table',
        schema='tumodo',
        order_by='currency_id'
    )
}}

SELECT
    toInt32(currency_id) AS currency_id,
    coalesce(toString(currency_code), '') AS currency_code,
    coalesce(toString(currency_iso), '') AS currency_iso,
    coalesce(toString(currency_symbol), '') AS currency_symbol,
    coalesce(toString(locale_name), '') AS locale_name,
    toNullable(toString(currency_banner_code)) AS currency_banner_code
    FROM mysql({{ var('mysql_3_conn') }}, 'currency', {{ var('mysql_3_auth') }})