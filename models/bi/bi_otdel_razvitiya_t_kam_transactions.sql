{{
    config(
        alias='otdel_razvitiya_t_kam_transactions',
        materialized='table',
        schema='bi',
        order_by='transaction_date'
    )
}}

WITH transactions_filtered AS (
    SELECT
        t.transaction_id,
        t.transaction_company_id,
        t.transaction_user_id,
        t.transaction_date,
        t.transaction_type,
        t.transaction_status,
        t.transaction_description,
        t.transaction_sell_total,
        t.transaction_net_total,
        t.transaction_penalty,
        t.transaction_fee,
        t.transaction_return_fee,
        t.transaction_mark_to_delete,
        t.transaction_provider_fee,
        t.transaction_summ - t.transaction_provider_fee AS transaction_summ,
        t.transaction_service_start_date,
        t.transaction_service_end_date,
        t.transaction_service_sub_id,
        multiIf(t.transaction_description LIKE '%За пользование Автоматизированной%', 1, 0) AS EtoSF
    FROM {{ ref('transactions') }} AS t
    WHERE t.transaction_status IN (2, 5)
      AND t.transaction_type != 301
      AND t.transaction_mark_to_delete = 0
      AND t.transaction_date >= toStartOfMonth(now() - toIntervalMonth(13))
),

companies AS (
    SELECT
        c.company_id,
        c.company_active,
        c.company_name,
        c.company_mark_to_delete,
        u.user_last_name,
        u.user_first_name,
        u.user_company_id,
        c.company_parent_id,
        c.company_contract_date,
        concat(u.user_last_name, ' ', u.user_first_name) AS `Сейлз Фамилия_Имя`
    FROM {{ ref('companies') }} AS c
    LEFT JOIN {{ ref('users') }} AS u ON u.user_id = c.company_responsible_manager_id
)

SELECT
    t.transaction_id,
    toDate(t.transaction_date) AS transaction_date,
    t.transaction_company_id,
    t.transaction_user_id,
    t.transaction_service_sub_id,
    t.transaction_type,
    t.transaction_status,
    t.transaction_sell_total,
    t.transaction_net_total,
    t.transaction_penalty,
    t.transaction_fee,
    t.transaction_return_fee,
    t.transaction_mark_to_delete,
    t.transaction_provider_fee,
    t.transaction_summ,
    t.transaction_service_start_date,
    t.transaction_service_end_date,
    c.company_parent_id,
    c.`Сейлз Фамилия_Имя`,
    c.user_last_name AS `c.user_last_name`,
    c.company_name,
    c.company_active,
    c.company_mark_to_delete,
    c.company_contract_date,
    multiIf(
        t.transaction_status = 2,
        (t.transaction_sell_total + t.transaction_penalty) - (t.transaction_net_total + t.transaction_penalty),
        (-1 * (t.transaction_sell_total - t.transaction_penalty)) - (-1 * (t.transaction_net_total - t.transaction_penalty))
    ) AS Delta,
    multiIf(t.transaction_status = 2, t.transaction_fee, t.transaction_return_fee) AS `Сбор`,
    multiIf(
        t.transaction_type IN (1, 4),
        multiIf(t.transaction_status = 2, t.transaction_fee, t.transaction_return_fee),
        0
    ) AS `Сбор_1_4`,
    multiIf(t.transaction_type IN (1, 4), 1, 0) AS special_transactions,
    t.EtoSF
FROM companies AS c
INNER JOIN transactions_filtered AS t ON t.transaction_company_id = c.company_id
LEFT JOIN {{ ref('users') }} AS u2 ON u2.user_id = t.transaction_user_id
SETTINGS
    max_memory_usage = 10000000000,
    max_bytes_before_external_group_by = 4000000000,
    max_bytes_before_external_sort = 4000000000