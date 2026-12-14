
with actions as (
    select * from {{ref('stg_actions')}}
),

staged as (
    SELECT
        action_id,
        bill_id,
        action_date,
        text,
        action_type,
        action_code,
        source_system,
        CASE 
            WHEN action_type = 'IntroReferral' THEN 'Committee'
            WHEN action_type = 'Committee' THEN 'Committee'
            WHEN action_type = 'Calendars' THEN 'Committee'
            WHEN action_type = 'Discharge' THEN 'Floor'
            -- Passed House (8000) / Senate (17000). GovInfo types these as 'Floor',
            -- so they must be matched before the general Floor rule
            WHEN action_code IN ('8000', '17000') THEN 'Passed Chamber'
            WHEN action_type = 'Floor' THEN 'Floor'
            WHEN action_type = 'President' THEN 'Passed Chamber'
            -- Both chambers have passed a version and are reconciling them
            WHEN action_type = 'ResolvingDifferences' THEN 'Passed Chamber'
            -- GovInfo's 'NotUsed' type; only these two codes mean "resolving differences"
            WHEN action_type = 'NotUsed' AND action_code IN ('19500', '20500') THEN 'Passed Chamber'
            -- A vetoed bill passed both chambers but did not become law
            WHEN action_type = 'Veto' THEN 'Passed Chamber'
            WHEN action_type = 'BecameLaw' THEN 'Became Law'
            ELSE  'Unmapped'
        END AS canonical_stage,
        CASE
            WHEN action_type = 'IntroReferral' THEN 2
            WHEN action_type = 'Committee' THEN 2
            WHEN action_type = 'Calendars' THEN 2
            WHEN action_type = 'Discharge' THEN 3
            WHEN action_code IN ('8000', '17000') THEN 4
            WHEN action_type = 'Floor' THEN 3
            WHEN action_type = 'President' THEN 4
            WHEN action_type = 'ResolvingDifferences' THEN 4
            WHEN action_type = 'NotUsed' AND action_code IN ('19500', '20500') THEN 4
            WHEN action_type = 'Veto' THEN 4
            WHEN action_type = 'BecameLaw' THEN 5
            ELSE  null
        END AS stage_order
        FROM actions
)
select * from staged