{{
    config(
        alias='avia_search_results_directions',
        materialized='incremental',
        incremental_strategy='append',
        engine='MergeTree()',
        order_by='direction_id'
    )
}}

SELECT
    direction_id,
    direction_result_id,
    direction_elapsed,
    direction_non_refundable,
    direction_notified
    FROM mysql({{ var('mysql_1_conn') }}, 'avia_search_results_directions', {{ var('mysql_1_auth') }})
{% if is_incremental() %}
WHERE direction_id > (SELECT coalesce(max(direction_id), 0) FROM {{ this }})
{% endif %}