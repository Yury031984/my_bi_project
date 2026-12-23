{{
    config(
        alias='message_groups',
        materialized='table',
        engine='MergeTree()',
        order_by='message_group_id'
    )
}}

    SELECT
        message_group_id,
        message_group_created_at,
        message_group_updated_at,
        message_group_mark_to_delete,
        message_group_name,
        message_group_type,
        message_group_link_type,
        message_group_link_id,
        message_group_last_message_role,
        message_group_last_message_id,
        message_group_status,
        message_group_author_id,
        message_group_client_company_id,
        message_group_closed_by_id,
        message_group_old_dialog_id
    FROM mysql({{ var('mysql_1_conn') }}, 'message_groups', {{ var('mysql_1_auth') }})