{{
    config(
        schema='bi',
        alias='sp_admin_currency_value',
        materialized='table',
        engine='MergeTree()',
        order_by='date'
    )
}}

SELECT
    toDateTime(currency_value_created_at) AS date,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 1  AND currency_value_to_currency_id = 1 AND currency_value_currency_source_id = 2) AS Decimal(18, 6)) AS RUB_RUB,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 1  AND currency_value_to_currency_id = 3 AND currency_value_currency_source_id = 2) AS Decimal(18, 6)) AS RUB_USD,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 1  AND currency_value_to_currency_id = 2 AND currency_value_currency_source_id = 2) AS Decimal(18, 6)) AS RUB_EUR,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 2  AND currency_value_to_currency_id = 1 AND currency_value_currency_source_id = 2) AS Decimal(18, 6)) AS EUR_RUB,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 2  AND currency_value_to_currency_id = 3 AND currency_value_currency_source_id = 1) AS Decimal(18, 6)) AS EUR_USD,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 2  AND currency_value_to_currency_id = 2 AND currency_value_currency_source_id = 1) AS Decimal(18, 6)) AS EUR_EUR,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 3  AND currency_value_to_currency_id = 1 AND currency_value_currency_source_id = 2) AS Decimal(18, 6)) AS USD_RUB,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 3  AND currency_value_to_currency_id = 2 AND currency_value_currency_source_id = 1) AS Decimal(18, 6)) AS USD_EUR,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 3  AND currency_value_to_currency_id = 3 AND currency_value_currency_source_id = 1) AS Decimal(18, 6)) AS USD_USD,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 84 AND currency_value_to_currency_id = 2 AND currency_value_currency_source_id = 1) AS Decimal(18, 6)) AS KZT_EUR,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 84 AND currency_value_to_currency_id = 3 AND currency_value_currency_source_id = 1) AS Decimal(18, 6)) AS KZT_USD,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 84 AND currency_value_to_currency_id = 1 AND currency_value_currency_source_id = 2) AS Decimal(18, 6)) AS KZT_RUB,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 4  AND currency_value_to_currency_id = 2 AND currency_value_currency_source_id = 1) AS Decimal(18, 6)) AS AED_EUR,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 4  AND currency_value_to_currency_id = 3 AND currency_value_currency_source_id = 1) AS Decimal(18, 6)) AS AED_USD,
    CAST(sumIf(currency_value_amount, currency_value_from_currency_id = 4  AND currency_value_to_currency_id = 1 AND currency_value_currency_source_id = 2) AS Decimal(18, 6)) AS AED_RUB
FROM {{ ref('currency_value') }}
GROUP BY date
ORDER BY date ASC
