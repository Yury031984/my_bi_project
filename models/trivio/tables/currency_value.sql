{{
    config(
        alias='currency_value',
        materialized='incremental',
        incremental_strategy='append',
        engine='MergeTree()',
        order_by='currency_value_id'
    )
}}

SELECT
    currency_value_id,
    currency_value_currency_id,
    currency_value_from_currency_id,
    currency_value_to_currency_id,
    currency_value_amount,
    currency_value_created_at,
    currency_value_updated_at,
    currency_value_currency_source_id
    FROM mysql({{ var('mysql_1_conn') }}, 'currency_value', {{ var('mysql_1_auth') }})
{% if is_incremental() %}
WHERE currency_value_id > (
    SELECT coalesce(max(currency_value_id), 0)
    FROM {{ this }}
)
{% endif %}