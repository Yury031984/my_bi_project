{{
    config(
        alias='currency_value_data',
        materialized='table',
        schema='bi',
        order_by='date'
    )
}}

WITH all_rates AS (
    SELECT
        currency_value_created_at AS date,
        currency_value_amount AS rate,
        currency_value_from_currency_id AS from_id,
        currency_value_to_currency_id AS to_id,
        row_number() OVER (
            PARTITION BY currency_value_created_at, currency_value_from_currency_id, currency_value_to_currency_id 
            ORDER BY currency_value_updated_at DESC
        ) AS rn
    FROM {{ ref('currency_value') }}
    WHERE currency_value_currency_source_id = 1
      AND currency_value_from_currency_id IN (2, 3, 4, 60, 68, 84, 121, 126)
      AND currency_value_to_currency_id IN (2, 3, 4, 60, 68, 84, 121, 126)
)

SELECT
    date,
    sum(multiIf((from_id = 3) AND (to_id = 4), rate, 0)) AS USD_AED,
    sum(multiIf((from_id = 4) AND (to_id = 4), rate, 0)) AS AED_AED,
    sum(multiIf((from_id = 3) AND (to_id = 3), rate, 0)) AS USD_USD,
    sum(multiIf((from_id = 4) AND (to_id = 3), rate, 0)) AS AED_USD,
    sum(multiIf((from_id = 60) AND (to_id = 3), rate, 0)) AS HKD_USD,
    sum(multiIf((from_id = 60) AND (to_id = 4), rate, 0)) AS HKD_AED,
    sum(multiIf((from_id = 68) AND (to_id = 3), rate, 0)) AS INR_USD,
    sum(multiIf((from_id = 68) AND (to_id = 4), rate, 0)) AS INR_AED,
    sum(multiIf((from_id = 84) AND (to_id = 3), rate, 0)) AS KZT_USD,
    sum(multiIf((from_id = 84) AND (to_id = 4), rate, 0)) AS KZT_AED,
    sum(multiIf((from_id = 121) AND (to_id = 3), rate, 0)) AS QAR_USD,
    sum(multiIf((from_id = 121) AND (to_id = 4), rate, 0)) AS QAR_AED,
    sum(multiIf((from_id = 126) AND (to_id = 3), rate, 0)) AS SAR_USD,
    sum(multiIf((from_id = 126) AND (to_id = 4), rate, 0)) AS SAR_AED,
    sum(multiIf((from_id = 3) AND (to_id = 60), rate, 0)) AS USD_HKD,
    sum(multiIf((from_id = 4) AND (to_id = 60), rate, 0)) AS AED_HKD,
    sum(multiIf((from_id = 60) AND (to_id = 60), rate, 0)) AS HKD_HKD,
    sum(multiIf((from_id = 68) AND (to_id = 60), rate, 0)) AS INR_HKD,
    sum(multiIf((from_id = 84) AND (to_id = 60), rate, 0)) AS KZT_HKD,
    sum(multiIf((from_id = 121) AND (to_id = 60), rate, 0)) AS QAR_HKD,
    sum(multiIf((from_id = 126) AND (to_id = 60), rate, 0)) AS SAR_HKD,
    sum(multiIf((from_id = 3) AND (to_id = 68), rate, 0)) AS USD_INR,
    sum(multiIf((from_id = 4) AND (to_id = 68), rate, 0)) AS AED_INR,
    sum(multiIf((from_id = 60) AND (to_id = 68), rate, 0)) AS HKD_INR,
    sum(multiIf((from_id = 68) AND (to_id = 68), rate, 0)) AS INR_INR,
    sum(multiIf((from_id = 84) AND (to_id = 68), rate, 0)) AS KZT_INR,
    sum(multiIf((from_id = 121) AND (to_id = 68), rate, 0)) AS QAR_INR,
    sum(multiIf((from_id = 126) AND (to_id = 68), rate, 0)) AS SAR_INR,
    sum(multiIf((from_id = 3) AND (to_id = 84), rate, 0)) AS USD_KZT,
    sum(multiIf((from_id = 4) AND (to_id = 84), rate, 0)) AS AED_KZT,
    sum(multiIf((from_id = 60) AND (to_id = 84), rate, 0)) AS HKD_KZT,
    sum(multiIf((from_id = 68) AND (to_id = 84), rate, 0)) AS INR_KZT,
    sum(multiIf((from_id = 84) AND (to_id = 84), rate, 0)) AS KZT_KZT,
    sum(multiIf((from_id = 121) AND (to_id = 84), rate, 0)) AS QAR_KZT,
    sum(multiIf((from_id = 126) AND (to_id = 84), rate, 0)) AS SAR_KZT,
    sum(multiIf((from_id = 3) AND (to_id = 121), rate, 0)) AS USD_QAR,
    sum(multiIf((from_id = 4) AND (to_id = 121), rate, 0)) AS AED_QAR,
    sum(multiIf((from_id = 60) AND (to_id = 121), rate, 0)) AS HKD_QAR,
    sum(multiIf((from_id = 68) AND (to_id = 121), rate, 0)) AS INR_QAR,
    sum(multiIf((from_id = 84) AND (to_id = 121), rate, 0)) AS KZT_QAR,
    sum(multiIf((from_id = 121) AND (to_id = 121), rate, 0)) AS QAR_QAR,
    sum(multiIf((from_id = 126) AND (to_id = 121), rate, 0)) AS SAR_QAR,
    sum(multiIf((from_id = 3) AND (to_id = 126), rate, 0)) AS USD_SAR,
    sum(multiIf((from_id = 4) AND (to_id = 126), rate, 0)) AS AED_SAR,
    sum(multiIf((from_id = 60) AND (to_id = 126), rate, 0)) AS HKD_SAR,
    sum(multiIf((from_id = 68) AND (to_id = 126), rate, 0)) AS INR_SAR,
    sum(multiIf((from_id = 84) AND (to_id = 126), rate, 0)) AS KZT_SAR,
    sum(multiIf((from_id = 121) AND (to_id = 126), rate, 0)) AS QAR_SAR,
    sum(multiIf((from_id = 126) AND (to_id = 126), rate, 0)) AS SAR_SAR,
    sum(multiIf((from_id = 3) AND (to_id = 2), rate, 0)) AS USD_EUR,
    sum(multiIf((from_id = 4) AND (to_id = 2), rate, 0)) AS AED_EUR,
    sum(multiIf((from_id = 60) AND (to_id = 2), rate, 0)) AS HKD_EUR,
    sum(multiIf((from_id = 68) AND (to_id = 2), rate, 0)) AS INR_EUR,
    sum(multiIf((from_id = 84) AND (to_id = 2), rate, 0)) AS KZT_EUR,
    sum(multiIf((from_id = 121) AND (to_id = 2), rate, 0)) AS QAR_EUR,
    sum(multiIf((from_id = 126) AND (to_id = 2), rate, 0)) AS SAR_EUR,
    sum(multiIf((from_id = 2) AND (to_id = 3), rate, 0)) AS EUR_USD,
    sum(multiIf((from_id = 2) AND (to_id = 4), rate, 0)) AS EUR_AED,
    sum(multiIf((from_id = 2) AND (to_id = 60), rate, 0)) AS EUR_HKD,
    sum(multiIf((from_id = 2) AND (to_id = 68), rate, 0)) AS EUR_INR,
    sum(multiIf((from_id = 2) AND (to_id = 84), rate, 0)) AS EUR_KZT,
    sum(multiIf((from_id = 2) AND (to_id = 121), rate, 0)) AS EUR_QAR,
    sum(multiIf((from_id = 2) AND (to_id = 126), rate, 0)) AS EUR_SAR,
    sum(multiIf((from_id = 2) AND (to_id = 2), rate, 0)) AS EUR_EUR
FROM all_rates
WHERE rn = 1
GROUP BY date
ORDER BY date ASC