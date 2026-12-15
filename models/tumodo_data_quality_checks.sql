{{
    config(
        schema = 'tumodo',
        alias='tumodo_data_quality_checks',
        materialized='table',
        engine='MergeTree()',
        order_by='table_name'
    )
}}

{% set tables = [
    {'model': 'tumodo_companies', 'mysql_table': 'companies', 'id_col': 'company_id', 'watermark_col': none, 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'tumodo_company_history', 'mysql_table': 'company_history', 'id_col': 'company_history_id', 'watermark_col': 'company_history_date', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'tumodo_currency', 'mysql_table': 'currency', 'id_col': 'currency_id', 'watermark_col': 'currency_id', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'tumodo_hotels_regions', 'mysql_table': 'hotels_regions', 'id_col': 'hotel_region_id_new', 'watermark_col': 'hotel_region_updated_at', 'date_col': none, 'final': false, 'is_hotels': true},
    {'model': 'tumodo_hotels_services', 'mysql_table': 'hotels_services', 'id_col': 'hotel_service_id', 'watermark_col': 'hotel_service_date', 'date_col': 'hotel_service_date', 'final': false, 'is_hotels': false},
    {'model': 'tumodo_hotels', 'mysql_table': 'hotels', 'id_col': 'hotel_id', 'watermark_col': 'hotel_updated_at', 'date_col': none, 'final': false, 'is_hotels': true},
    {'model': 'tumodo_points_of_sale', 'mysql_table': 'points_of_sale', 'id_col': 'point_of_sale_id', 'watermark_col': none, 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'tumodo_service_types', 'mysql_table': 'service_types', 'id_col': 'service_type_id', 'watermark_col': none, 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'tumodo_transactions', 'mysql_table': 'transactions', 'id_col': 'transaction_id', 'watermark_col': 'transaction_date', 'date_col': none, 'final': false, 'is_hotels': false},
    {'model': 'tumodo_users', 'mysql_table': 'users', 'id_col': 'user_id', 'watermark_col': 'user_add_date', 'date_col': none, 'final': false, 'is_hotels': false}
] %}

WITH
{% for t in tables %}
{% set conn = var('mysql_4_conn') if t.is_hotels else var('mysql_3_conn') %}
{% set auth = var('mysql_4_auth') if t.is_hotels else var('mysql_3_auth') %}

{{ t.model }}_ch AS (
    SELECT
        count(*) AS total_rows,
        count(DISTINCT {{ t.id_col }}) AS unique_rows
        {% if t.watermark_col %}
        , max({{ t.watermark_col }}) AS max_wm
        {% endif %}
    FROM {{ ref(t.model) }} {% if t.final %}FINAL{% endif %}
    {% if t.date_col %}
    WHERE {{ t.date_col }} >= '2024-01-01'
    {% endif %}
),
{{ t.model }}_my AS (
    SELECT
        count(*) AS mysql_rows
    FROM mysql({{ conn }}, '{{ t.mysql_table }}', {{ auth }})
    {% set conds = [] %}
    {% if t.watermark_col %}
        {% do conds.append(t.watermark_col ~ ' <= (SELECT max_wm FROM ' ~ t.model ~ '_ch)') %}
    {% endif %}
    {% if t.date_col %}
        {% do conds.append(t.date_col ~ " >= '2024-01-01'") %}
    {% endif %}
    {% if conds %}
    WHERE {{ conds | join('\n      AND ') }}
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
    abs(count_diff) >= 10, 'ERROR',
    count_diff != 0, 'WARN',
    'OK'
    ) AS status,
    checked_at
FROM combined