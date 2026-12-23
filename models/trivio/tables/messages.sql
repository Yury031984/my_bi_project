{{
    config(
        alias='messages',
        materialized='incremental',
        incremental_strategy='delete+insert',
        unique_key='message_id',
        partition_by='toYYYYMM(message_created_at)',
        order_by='message_id',
        on_schema_change='ignore'
    )
}}

{% set watermark = '1970-01-01 00:00:00' %}
{% if is_incremental() %}
    {% set max_ts_query %}
        SELECT coalesce(
            toString(max(message_updated_at) - INTERVAL 7 DAY)
        )
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_ts_query) %}
    {% if execute and results %}
        {% set watermark = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

SELECT
    message_id,
    toDateTime64(message_created_at, 0) AS message_created_at,
    toDateTime64(message_updated_at, 0) AS message_updated_at,
    message_mark_to_delete,
    message_group_id,
    if(message_author_id IS NULL, NULL, message_author_id) AS message_author_id,
    message_author_role,
    message_type,
    message_text,
    if(message_parent_message_id IS NULL, NULL, message_parent_message_id) AS message_parent_message_id,
    if(message_old_dialog_id IS NULL, NULL, message_old_dialog_id) AS message_old_dialog_id,
    if(message_old_dialog_message_id IS NULL, NULL, message_old_dialog_message_id) AS message_old_dialog_message_id,
    if(message_edited_by_id IS NULL, NULL, message_edited_by_id) AS message_edited_by_id
FROM mysql({{ var('mysql_1_conn') }}, 'messages', {{ var('mysql_1_auth') }})
{% if is_incremental() %}
WHERE message_updated_at >= '{{ watermark }}'
  AND message_updated_at <= now('Europe/Moscow')
{% endif %}
QUALIFY row_number() OVER (PARTITION BY message_id ORDER BY message_updated_at DESC) = 1