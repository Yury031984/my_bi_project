{{
    config(
        schema='bi',
        alias='sp_admin_transactions',
        materialized='table',
        engine='MergeTree()',
        order_by='transaction_date'
    )
}}


WITH
    gds AS (
        SELECT
            gds_s.service_id,
            gds_s.service_base_service_id,
            as_.avia_service_gds
        FROM {{ ref('services') }} AS gds_s
        LEFT JOIN {{ ref('transactions') }} AS gds_t
            ON gds_t.transaction_service_id = gds_s.service_base_service_id
        LEFT JOIN {{ ref('avia_services') }} AS as_
            ON as_.avia_service_id = gds_t.transaction_service_sub_id
    ),
    service_stats AS (
        SELECT
            sst.transaction_service_id,
            max(multiIf(sst.transaction_status = 1, 1, 0)) AS has_status_1,
            max(multiIf(sst.transaction_status = 2, 1, 0)) AS has_status_2,
            max(multiIf(sst.transaction_status = 5, 1, 0)) AS has_status_5,
            min(sst.transaction_order_id) AS min_order_id
        FROM {{ ref('transactions') }} AS sst
        WHERE sst.transaction_status IN (1, 2, 5)
          AND sst.transaction_date >= (today() - toIntervalMonth(12))
          AND sst.transaction_mark_to_delete = 0
        GROUP BY sst.transaction_service_id
    ),
    min_order_transactions AS (
        SELECT
            mot_.transaction_service_id,
            mot_.transaction_id AS min_order_transaction_id
        FROM {{ ref('transactions') }} AS mot_
        INNER JOIN service_stats AS ss
            ON mot_.transaction_service_id = ss.transaction_service_id
        WHERE mot_.transaction_order_id = ss.min_order_id
          AND mot_.transaction_status = 1
          AND mot_.transaction_date >= (today() - toIntervalMonth(12))
        GROUP BY mot_.transaction_service_id, mot_.transaction_id
    ),
    transaction_calculated AS (
        SELECT
            tcalc.transaction_id,
            tcalc.transaction_order_id,
            tcalc.transaction_service_id,
            tcalc.transaction_status,
            tcalc.transaction_user_id,
            multiIf(
                (ss.has_status_1 = 1) AND (ss.has_status_2 = 1) AND (ss.has_status_5 = 1),
                    multiIf((tcalc.transaction_status IN (1, 5)) AND (tcu.user_is_manager = 1),
                            coalesce(mot.min_order_transaction_id, tcalc.transaction_id), NULL),
                (ss.has_status_1 = 1) AND (ss.has_status_2 = 1) AND (ss.has_status_5 = 0),
                    multiIf((tcalc.transaction_status = 1) AND (tcu.user_is_manager = 1),
                            coalesce(mot.min_order_transaction_id, tcalc.transaction_id), NULL),
                (ss.has_status_2 = 1) AND (ss.has_status_5 = 1) AND (ss.has_status_1 = 0),
                    multiIf((tcalc.transaction_status IN (2, 5)) AND (tcu.user_is_manager = 1),
                            tcalc.transaction_id, NULL),
                (ss.has_status_1 = 1) AND (ss.has_status_2 = 0) AND (ss.has_status_5 = 0), NULL,
                (ss.has_status_1 = 0) AND (ss.has_status_2 = 1) AND (ss.has_status_5 = 0),
                    multiIf((tcalc.transaction_status = 2) AND (tcu.user_is_manager = 1),
                            tcalc.transaction_id, NULL),
                NULL
            ) AS calculated_transaction_id
        FROM {{ ref('transactions') }} AS tcalc
        LEFT JOIN service_stats AS ss
            ON tcalc.transaction_service_id = ss.transaction_service_id
        LEFT JOIN min_order_transactions AS mot
            ON tcalc.transaction_service_id = mot.transaction_service_id
        LEFT JOIN {{ ref('users') }} AS tcu
            ON tcu.user_id = tcalc.transaction_user_id
        WHERE tcalc.transaction_status IN (1, 2, 5)
          AND tcalc.transaction_date >= (today() - toIntervalMonth(12))
    )

SELECT
    t.transaction_id AS old_transaction_id,
    t.transaction_order_id AS transaction_order_id,
    t.transaction_company_id AS transaction_company_id,
    t.transaction_user_id AS transaction_user_id,
    t.transaction_passenger_uid AS transaction_passenger_uid,
    formatDateTime(t.transaction_date, '%Y-%m-%d') AS transaction_date,
    t.transaction_type AS transaction_type,
    t.transaction_status AS transaction_status,
    t.transaction_service_id AS transaction_service_id,
    t.transaction_service_sub_id AS transaction_service_sub_id,
    t.transaction_summ AS transaction_summ,
    t.transaction_mark_to_delete AS transaction_mark_to_delete,
    t.transaction_account_id AS transaction_account_id,
    t.transaction_provider_id AS transaction_provider_id,
    t.transaction_provider AS transaction_provider,
    multiIf(
        (multiIf(t.transaction_type = 1, multiIf(t.transaction_description LIKE '%Обмен%', 3, t.transaction_status = 5, 4, t.transaction_account_id = 0, 2, 1), NULL) = 3)
            AND (a_s.avia_service_gds = 'Sabre'), 22,
        (multiIf(t.transaction_type = 1, multiIf(t.transaction_description LIKE '%Обмен%', 3, t.transaction_status = 5, 4, t.transaction_account_id = 0, 2, 1), NULL) = 3)
            AND ((a_s.avia_service_gds = 'Amadeus') OR (t.transaction_provider_id = 4644)), 23,
        (multiIf(t.transaction_type = 1, multiIf(t.transaction_description LIKE '%Обмен%', 3, t.transaction_status = 5, 4, t.transaction_account_id = 0, 2, 1), NULL) = 4)
            AND ((a_s.avia_service_gds = 'Amadeus') OR (t.transaction_provider_id = 4644)), 24,
        (multiIf(t.transaction_type = 1, multiIf(t.transaction_description LIKE '%Обмен%', 3, t.transaction_status = 5, 4, t.transaction_account_id = 0, 2, 1), NULL) = 4)
            AND (a_s.avia_service_gds = 'Sabre'), 25,
        multiIf(t.transaction_type = 1, multiIf(t.transaction_description LIKE '%Обмен%', 3, t.transaction_status = 5, 4, t.transaction_account_id = 0, 2, 1), NULL)
    ) AS `TP_Авиа`,
    multiIf(
        t.transaction_type IN (10, 40),
        multiIf((gds.avia_service_gds LIKE 'Amadeus') OR (t.transaction_provider_id = 4644), 26,
                gds.avia_service_gds LIKE 'Sabre', 27, 14),
        NULL
    ) AS `TP_Авиа_доп`,
    multiIf(
        (t.transaction_type = 7) AND (t.transaction_account_id > 0), 11,
        (t.transaction_type = 23) OR ((t.transaction_type = 7) AND (t.transaction_account_id = 0)), 12,
        NULL
    ) AS `TP_Автобус`,
    multiIf((t.transaction_type = 5) OR (t.transaction_type = 22), 10, NULL) AS `TP_Аэроэкспресс`,
    multiIf((t.transaction_type = 18) OR (t.transaction_type = 24), 17, NULL) AS `TP_ВизыПригл`,
    multiIf((t.transaction_type = 19) OR (t.transaction_type = 30), 18, NULL) AS `TP_ВипЗалы`,
    multiIf(t.transaction_type = 28, 21, NULL) AS `TP_ДелПр`,
    multiIf(t.transaction_type IN (101, 102, 104, 201, 202, 204), 20, NULL) AS `TP_ДопСборыШтрафы`,
    multiIf(
        t.transaction_type IN (4, 29),
        multiIf(t.transaction_status = 5, 7, t.transaction_account_id = 0, 6, 5),
        NULL
    ) AS `TP_ЖД`,
    multiIf((t.transaction_type = 21) OR (t.transaction_type = 25), 19, NULL) AS `TP_Мероприятия`,
    multiIf((t.transaction_type = 2) OR (t.transaction_type = 11), 8, NULL) AS `TP_Отели`,
    multiIf((t.transaction_type = 14) AND (t.transaction_description LIKE '%полис%'), 13, NULL) AS `TP_Страхование`,
    if(t.transaction_type = 52, 29, NULL) AS `TP_Автобус_доп`,
    if(t.transaction_type = 53, 30, NULL) AS `TP_ЖД_доп`,
    if(t.transaction_type = 50, 31, NULL) AS `TP_Трансфер_доп`,
    multiIf((t.transaction_type = 20) AND (t.transaction_account_id = 0), 28, NULL) AS `TP_СтрахованиеПр`,
    multiIf(t.transaction_type IN (3, 12, 16), 9, NULL) AS `TP_Трансферы`,
    multiIf(t.transaction_type = 15, 16, NULL) AS `TP_Трансферы_Аренда`,
    multiIf((t.transaction_description NOT ILIKE '%обмен%') AND (t.transaction_status IN (1, 2)), tc.calculated_transaction_id, NULL) AS `Выписка`,
    multiIf(t.transaction_status = 5, tc.calculated_transaction_id, NULL) AS `Возвраты`,
    multiIf((t.transaction_description ILIKE '%Обмен%') AND (t.transaction_status = 2), tc.calculated_transaction_id, NULL) AS `Обмены`,
    multiIf(t.transaction_account_id > 0, tc.calculated_transaction_id, NULL) AS `Онлайн`,
    multiIf((t.transaction_account_id = 0) AND (t.transaction_status IN (2, 5)), tc.calculated_transaction_id, NULL) AS `Оффлайн`,
    multiIf(
        t.transaction_type IN (14, 123),
        multiIf(t.transaction_description LIKE '%автобус%', 23,
                t.transaction_description LIKE '%полис%', 20,
                t.transaction_type),
        t.transaction_type
    ) AS NewType,
    tc.calculated_transaction_id AS transaction_id,
    gds.avia_service_gds AS avia_service_gds
FROM {{ ref('transactions') }} AS t
LEFT JOIN {{ ref('avia_services') }} AS a_s ON a_s.avia_service_id = t.transaction_service_sub_id
LEFT JOIN {{ ref('users') }} AS u ON u.user_id = t.transaction_user_id
LEFT JOIN transaction_calculated AS tc ON t.transaction_id = tc.transaction_id
LEFT JOIN gds ON gds.service_id = t.transaction_service_id
WHERE t.transaction_status IN (1, 2, 5)
  AND t.transaction_date >= (today() - toIntervalMonth(12))
  AND t.transaction_user_id != 1
  AND t.transaction_mark_to_delete = 0
  AND t.transaction_type != 301
QUALIFY row_number() OVER (PARTITION BY t.transaction_id) = 1
SETTINGS max_memory_usage = 12000000000,
         max_bytes_before_external_group_by = 4000000000,
         max_bytes_before_external_sort = 4000000000,
         join_algorithm = 'partial_merge'