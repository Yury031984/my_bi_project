{{
    config(
        materialized='incremental',
        incremental_strategy='append',
        engine='ReplacingMergeTree()',
        order_by='result_id',
        on_schema_change='ignore'
    )
}}

{% set last_id = 0 %}
{% if is_incremental() %}
    {% set max_id_query %}
        SELECT coalesce(max(result_id), 0) FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_id_query) %}
    {% if execute %}
        {% set last_id = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

SELECT
    result_id,
    result_validating_carrier,
    result_non_refundable,
    if(
        result_last_ticket_date < '1970-01-02 00:00:00',
        toDateTime('1970-01-02 00:00:00'),
        result_last_ticket_date
    ) AS result_last_ticket_date
FROM mysql({{ var('mysql_1_conn') }}, 'avia_search_results', {{ var('mysql_1_auth') }})
{% if is_incremental() %}
WHERE result_id > {{ last_id }}
{% endif %}
