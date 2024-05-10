create materialized view feasibility_import.citeline_investigator_metrics_v as

-- Get the quality (KRI) metrics for each matched citeline investigator
-- Excluding AERATE (per spec) and ERRATE since it's not a KRI
with quality_per_site as (
select
	inv_ref.ctms_site_row_id,
	inv_ref.investigator_id,
	kri.kriname,
	kri.score
from
	feasibility_import.investigator_reference_ctms_citeline_v inv_ref
join feasibility_import.kri_xlsx kri on
	inv_ref.ctms_site_row_id = kri.ctms_site_row_id
where
	inv_ref.investigator_id is not null
	and 
kri.kriname in ('DET', 'IPDRATE', 'MQRT', 'MVRATE', 'SAERATE', 'SDRATE', 'SFRATE', 'SQRATE', 'TDRATE')
	and 
kri.score is not null
	and
kri.score != 'NaN'
),
-- Average all KRI metrics per investigator
quality_per_inv as (
select
	investigator_id,
	avg(score) as quality_per_investigator
from
	quality_per_site
group by
	investigator_id
),
-- Get the enrollment metric for each matched citeline investigator
enrollment_per_site as (
select
	inv_ref.ctms_site_row_id,
	inv_ref.investigator_id,
	kri.krivalue
from
	feasibility_import.investigator_reference_ctms_citeline_v inv_ref
join feasibility_import.kri_xlsx kri on
	inv_ref.ctms_site_row_id = kri.ctms_site_row_id
where
	inv_ref.investigator_id is not null
	and 
kri.kriname = 'ERRATE'
	and 
kri.krivalue is not null
	and
kri.krivalue != 'NaN'
),
-- Average enrollment value per investigator
enrollment_per_inv as (
select
	investigator_id,
	avg(krivalue) as enrollment_per_investigator
from
	enrollment_per_site
group by
	investigator_id
),
-- Get flag for citeline investigator ids that have been matched to bgne investigators
matched_inv as (
select
	distinct investigator_id,
	'Y' as matched
from
	feasibility_import.investigator_reference_ctms_citeline_v
where
	investigator_id is not null
)

select
	ci.investigator_id,
	ci.investigator_full_name,
	coalesce(matched_inv.matched, 'N')
		as matched_internal_investigator,
	ci.city,
	ci.state,
	ci.country,
	ci.postal_code,
	ci.email_addresses,
	ci.phone_numbers,
	ci.primary_organization_name,
	ci.primary_organization_id,
	ci.all_affiliated_site,
	ci.investigator_specialties,
	ci.investigator_disease_tier,
	ci.trial_drugs,
	ci.regulatory_actions,
	ci.total_trials,
	ci.total_planned_trials,
	ci.total_ongoing_trials,
	ci.total_past_trials,
	ci.total_trials_phase_i_ii,
	ci.total_trials_phase_ii_iii,
	ci.total_trials_phase_iii,
	ci.total_trials_phase_iii_iv,
	ci.total_trials_phase_iv,
	quality_per_inv.quality_per_investigator,
	enrollment_per_inv.enrollment_per_investigator
from
	feasibility_import.citeline_investigator ci
left join matched_inv on
	ci.investigator_id = matched_inv.investigator_id
left join quality_per_inv on
	ci.investigator_id = quality_per_inv.investigator_id
left join enrollment_per_inv on
	ci.investigator_id = enrollment_per_inv.investigator_id
