{{
    config(
        alias='avia_search_results_segments',
        materialized='incremental',
        incremental_strategy='append',
        engine='MergeTree()',
        order_by='segment_segment_id'
    )
}}

{% set last_id = 0 %}
{% if is_incremental() %}
    {% set max_id_query %}
        SELECT coalesce(max(segment_segment_id), 0)
        FROM {{ this }}
    {% endset %}
    {% set results = run_query(max_id_query) %}
    {% if execute and results %}
        {% set last_id = results.columns[0].values()[0] %}
    {% endif %}
{% endif %}

SELECT
    segment_segment_id,
    toInt32(segment_direction_id) AS segment_direction_id,
    segment_departure_airport,
    segment_departure_terminal,
    segment_departure_time,
    segment_arrival_airport,
    segment_arrival_terminal,
    segment_arrival_time,
    segment_flight_number,
    segment_operating_flight_number,
    segment_elapsed_time,
    segment_class,
    segment_marketing_airline,
    segment_operating_airline,
    segment_resbook_desig_code,
    segment_airequiptype,
    segment_fare_basis,
    segment_fare_global_ind,
    segment_marriage_group,
    segment_weight_adt,
    segment_weight_chd,
    segment_weight_inf,
    segment_breakpoint,
    segment_fare_adt,
    segment_fare_cnn,
    segment_fare_inf,
    segment_original_airline,
    segment_pieces_adt,
    segment_pieces_hand_adt,
    segment_weight_hand_adt,
    segment_departure_date,
    segment_refunded
FROM mysql({{ var('mysql_1_conn') }}, 'avia_search_results_segments', {{ var('mysql_1_auth') }})
WHERE segment_segment_id > {{ last_id }}