{{
    config(
        alias='provider_price_rules',
        materialized='table',
        engine='MergeTree()',
        order_by='provider_price_rule_id'
    )
}}

SELECT
    provider_price_rule_id,
    provider_price_rule_provider_id,
    provider_price_rule_company_id,
    provider_price_rule_agreement_id,
    provider_price_rule_contract_type,
    provider_price_rule_contract_commission,
    provider_price_rule_corp_contract_type,
    provider_price_rule_corp_contract_commission,
    provider_price_rule_created_at,
    provider_price_rule_updated_at,
    provider_price_rule_mark_to_delete
FROM mysql({{ var('mysql_1_conn') }}, 'provider_price_rules', {{ var('mysql_1_auth') }})