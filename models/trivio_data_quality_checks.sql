{{
    config(
        alias='data_quality_checks',
        materialized='table',
        engine='MergeTree()',
        order_by='table_name'
    )
}}

{% set tables = [
    {'model': 'accounts', 'mysql_table': 'accounts', 'id_col': 'account_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'airlines', 'mysql_table': 'airlines', 'id_col': 'airline_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'airports', 'mysql_table': 'airports', 'id_col': 'airport_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'avia_margin', 'mysql_table': 'avia_margin', 'id_col': 'avia_margin_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'avia_search_results', 'mysql_table': 'avia_search_results', 'id_col': 'result_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'avia_search_results_directions', 'mysql_table': 'avia_search_results_directions', 'id_col': 'direction_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'avia_search_results_segments', 'mysql_table': 'avia_search_results_segments', 'id_col': 'segment_segment_id', 'date_col': 'segment_departure_time', 'final': false, 'is_hotels': false},
    {'model': 'avia_services', 'mysql_table': 'avia_services', 'id_col': 'avia_service_id', 'date_col': 'avia_service_date', 'final': false, 'is_hotels': false},
    {'model': 'companies', 'mysql_table': 'companies', 'id_col': 'company_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'currency_value', 'mysql_table': 'currency_value', 'id_col': 'currency_value_id', 'date_col': 'currency_value_created_at', 'is_hotels': false},
    {'model': 'hotels', 'mysql_table': 'hotels', 'id_col': 'hotel_id', 'date_col': none, 'final': false, 'is_hotels': true},
    {'model': 'hotels_services', 'mysql_table': 'hotels_services', 'id_col': 'hotel_service_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'provider_hotels', 'mysql_table': 'provider_hotels', 'id_col': 'provider_hotel_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'service_types', 'mysql_table': 'service_types', 'id_col': 'service_type_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'services', 'mysql_table': 'services', 'id_col': 'service_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'transactions', 'mysql_table': 'transactions', 'id_col': 'transaction_id', 'date_col': 'transaction_date', 'is_hotels': false},
    {'model': 'users', 'mysql_table': 'users', 'id_col': 'user_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'company_history', 'mysql_table': 'company_history', 'id_col': 'company_history_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'provider_price_rules', 'mysql_table': 'provider_price_rules', 'id_col': 'provider_price_rule_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'orders', 'mysql_table': 'orders', 'id_col': 'order_id', 'date_col': 'order_date', 'is_hotels': false},
    {'model': 'avia_service_brand_data', 'mysql_table': 'avia_service_brand_data', 'id_col': 'avia_service_brand_data_id', 'date_col': 'avia_service_brand_data_created_at', 'is_hotels': false},
    {'model': 'messages', 'mysql_table': 'messages', 'id_col': 'message_id', 'date_col': 'message_created_at', 'is_hotels': false},
    {'model': 'message_groups', 'mysql_table': 'message_groups', 'id_col': 'message_group_id', 'date_col': none, 'final': false, 'is_hotels': false},
] %}

WITH
{% for t in tables %}
{% set conn = var('mysql_2_conn') if t.is_hotels else var('mysql_1_conn') %}
{% set auth = var('mysql_2_auth') if t.is_hotels else var('mysql_1_auth') %}
{{ t.model }}_ch AS (
    SELECT
        count(*) AS total_rows,
        uniqExact({{ t.id_col }}) AS unique_rows,
        max({{ t.id_col }}) AS max_id
    FROM {{ ref(t.model) }} {% if t.final %}FINAL{% endif %}
    {% if t.date_col %}
    WHERE {{ t.date_col }} >= '2024-01-01'
    {% endif %}
),
{{ t.model }}_my AS (
    SELECT
        count(*) AS mysql_rows
    FROM mysql({{ conn }}, '{{ t.mysql_table }}', {{ auth }})
    WHERE {{ t.id_col }} <= (SELECT max_id FROM {{ t.model }}_ch)
    {% if t.date_col %}
      AND {{ t.date_col }} >= '2024-01-01'
    {% endif %}
){% if not loop.last %},{% endif %}
{% endfor %}

, combined AS (
{% for t in tables %}
    SELECT
        '{{ t.model }}' AS table_name,
        ch.total_rows AS clickhouse_rows,
        my.mysql_rows AS mysql_rows,
        (my.mysql_rows - ch.total_rows) AS count_diff,
        (ch.total_rows - ch.unique_rows) AS duplicates_count,
        now('Europe/Moscow') AS checked_at
    FROM {{ t.model }}_ch AS ch
    CROSS JOIN {{ t.model }}_my AS my
    {% if not loop.last %}
    UNION ALL
    {% endif %}
{% endfor %}
)

SELECT
    table_name,
    clickhouse_rows,
    mysql_rows,
    count_diff,
    duplicates_count,
    multiIf(
    duplicates_count > 0, 'ERROR',
    abs(count_diff) > 10, 'ERROR',
    count_diff != 0, 'WARN',
    'OK'
    ) AS status,
    checked_at
FROM combined
