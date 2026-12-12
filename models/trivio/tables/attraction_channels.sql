{{
    config(
        alias='attraction_channels',
        materialized='table',
        engine='MergeTree()',
        order_by='attraction_channel_id'
    )
}}

    SELECT
        attraction_channel_id,
        attraction_channel_name,
        attraction_channel_mark_to_delete,
        attraction_channel_created_at,
        attraction_channel_updated_at,
    FROM mysql({{ var('mysql_1_conn') }}, 'attraction_channels', {{ var('mysql_1_auth') }})