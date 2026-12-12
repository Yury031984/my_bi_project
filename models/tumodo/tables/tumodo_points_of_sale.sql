{{
    config(
        alias='points_of_sale',
        materialized='table',
        schema='tumodo',
        order_by='point_of_sale_id'
    )
}}

SELECT
    toInt32(point_of_sale_id) AS point_of_sale_id,
    toNullable(toString(point_of_sale_name)) AS point_of_sale_name
    FROM mysql({{ var('mysql_3_conn') }}, 'points_of_sale', {{ var('mysql_3_auth') }})
