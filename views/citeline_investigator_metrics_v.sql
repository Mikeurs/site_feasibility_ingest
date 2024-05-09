create materialized view feasibility_import.citeline_investigator_metrics_v as

-- List of citeline investigator ids that have been matched to bgne investigators
with matched_investigators as (
select
	distinct investigator_id,
	true as matched_internal_investigator
from
	feasibility_import.investigator_reference_ctms_citeline_v
where
	investigator_id is not null
)
-- Add matched flag to citeline investigator list
select
	ci.*,
	mi.matched_internal_investigator
from
	feasibility_import.citeline_investigator ci
left join matched_investigators mi on
	ci.investigator_id = mi.investigator_id