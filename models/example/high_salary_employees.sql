{{ config(
    materialized='incremental',
    unique_key=['employee_id', 'project_id'],
    incremental_strategy='merge'
) }}

SELECT
    employee_id,
    project_id,
    project_name,
    salary,
    completion_status,
    CAST(date_chargement AS TIMESTAMP) AS date_chargement
FROM {{ source('staging', 'employee_projects') }}
{% if is_incremental() %}
  WHERE CAST(date_chargement AS TIMESTAMP) > COALESCE(
    (SELECT MAX(date_chargement) FROM {{ this }}),
    TIMESTAMP('1900-01-01')
  --  Donc si MAX(date_chargement) est NULL, alors on prend TIMESTAMP('1900-01-01')
  )
{% endif %}
