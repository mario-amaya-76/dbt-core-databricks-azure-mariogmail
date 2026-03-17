{{
    config(
        materialized='incremental',
        unique_key='lead_id'
    )
}}

with new_leads as (

    select
    *
    from
    {{ source('salesforce','lead') }}

    {% if is_incremental() %}

    -- Fivetran Salesforce connector uses PascalCase column names in Databricks
    where CreatedDate >= ( select max(CreatedDate) from {{ this }} )

    {% endif %}

)

-- Spark SQL does not allow referencing column aliases within the same SELECT list.
-- We compute the two date columns first in an intermediate CTE, then reference them below.
, leads_with_dates as (

    select
      *
      -- UNIFORM(1, 30, RANDOM()) → CAST(RAND() * 29 + 1 AS INT)
      -- DATEADD(day, -N, date)   → DATE_SUB(date, N)
      , DATE_SUB(current_date(), CAST(RAND() * 29 + 1 AS INT)) AS most_recent_website_visit
    from new_leads
    where
    not IsConverted
    and
    not IsDeleted

)

, leads_with_all_dates as (

    select
      *
      -- Reference most_recent_website_visit from the prior CTE (not allowed in same SELECT in Spark)
      -- UNIFORM(1, 365, RANDOM()) → CAST(RAND() * 364 + 1 AS INT)
      , DATE_SUB(most_recent_website_visit, CAST(RAND() * 364 + 1 AS INT)) AS first_website_visit_date
    from leads_with_dates

)

select
  Id                                                                      as lead_id
, FirstName
, LastName
, Title
, Company
, '2945 Parfet Drive, Lakewood, Colorado 80124'                          as address
, CreatedDate
, LeadSource
, Status
, Industry
-- DATEADD(day, -30, current_date()) → DATE_SUB(current_date(), 30)
, most_recent_website_visit
, first_website_visit_date
, case
    when most_recent_website_visit >= DATE_SUB(current_date(), 30)
    -- UNIFORM(0,15, RANDOM()) → CAST(RAND() * 15 AS INT)
    then CAST(RAND() * 15 AS INT)
    else 0
  end                                                                     as number_of_website_visits_last_30_days
  -- Hardcoded three-part Snowflake catalog path replaced with dbt source() reference
  -- position('.com' in email) → LOCATE('.com', email)
  -- order by random()         → ORDER BY RAND()
, (select
    substr(Email, 1, LOCATE('.com', Email) + 3)
    from {{ source('salesforce', 'user') }}
    ORDER BY RAND()
    limit 1)                                                              as assigned_rep
, case
    when day(first_website_visit_date) >= 0 then true
    else false
  end                                                                     as has_purchase_history
, case
    -- UNIFORM(0, 500000, RANDOM()) → CAST(RAND() * 500000 AS INT)
    when day(first_website_visit_date) >= 0 then CAST(RAND() * 500000 AS INT)
    else 0
  end                                                                     as lifetime_value
from leads_with_all_dates
