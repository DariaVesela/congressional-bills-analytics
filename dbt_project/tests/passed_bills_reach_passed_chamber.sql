-- Checks the action text rather than the codes the mapping uses, so it also
-- fails if GovInfo starts recording passage under a different code.
select distinct
    a.bill_id,
    d.furthest_stage_reached
from {{ ref('fct_bill_actions') }} a
join {{ ref('dim_bills') }} d on a.bill_id = d.bill_id
where a.text like 'Passed/agreed to in%'
    and d.furthest_stage_order < 4
