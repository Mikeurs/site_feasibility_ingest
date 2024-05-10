-- This view requires the tablefunc extension for the crosstab function
-- Install in a new database/schema with:
-- CREATE EXTENSION tablefunc SCHEMA feasibility_import;

create materialized view feasibility_import.beigene_investigator_kri_v as

-- Get percentiles from the KRI data
with kri_percentiles as (
select
	*
from
	feasibility_import.crosstab
(
  'select distinct ctms_site_row_id, kriname, NULLIF(percentile, ''NaN'') from feasibility_import.kri_xlsx order by 1',
	'select distinct kriname from feasibility_import.kri_xlsx order by 1'
)
as
(
    ctms_site_row_id text,
	AERATE_percentile float8,
	DET_percentile float8,
	ERRATE_percentile float8,
	IPDRATE_percentile float8,
	MQRT_percentile float8,
	MVRATE_percentile float8,
	SAERATE_percentile float8,
	SDRATE_percentile float8,
	SFRATE_percentile float8,
	SQRATE_percentile float8,
	TDRATE_percentile float8
)
),
-- Get scores from the KRI data
kri_scores as (
select
	*
from
	feasibility_import.crosstab
(
  'select distinct ctms_site_row_id, kriname, NULLIF(score, ''NaN'') from feasibility_import.kri_xlsx order by 1',
	'select distinct kriname from feasibility_import.kri_xlsx order by 1'
)
as
(
    ctms_site_row_id text,
	AERATE_score float8,
	DET_score float8,
	ERRATE_score float8,
	IPDRATE_score float8,
	MQRT_score float8,
	MVRATE_score float8,
	SAERATE_score float8,
	SDRATE_score float8,
	SFRATE_score float8,
	SQRATE_score float8,
	TDRATE_score float8
)
),
-- Get enrollment rates from KRI data
kri_enrollment as (
select distinct
	ctms_site_row_id,
	krivalue as enrollment_rate,
	score as enrollment_performance
from 
	feasibility_import.kri_xlsx
where 
	kriname = 'ERRATE'

),
-- Get a CRA name for each site from ctms_team_members
cra as (
select distinct on (site_row_id)
site_row_id as ctms_site_row_id,
last_name || ', ' || fst_name as cra_name
from feasibility_import.ctms_team_members
where team_level = 'SITE_TEAM' and role_nm = 'CRA'
order by site_row_id, start_dt desc
)

select
	inv_ref.ctms_site_row_id,
	inv_ref.investigator_id,
	ctms_study_sites.pi_lst_name || ', ' || ctms_study_sites.pi_fst_name
		as investigator_full_name,
	inv_ref.country,
	ctms_study.study_num as study,
	ctms_study.study_indc_icd9 as indication,
	ctms_study.portfolio,
	ctms_study.program,
	ctms_study.study_phase as phase,
	cra.cra_name,
	ctms_study_sites.pi_email as investigator_email,
	ctms_study_sites.site_name,
	ctms_study_sites.study_site_num as site_number,
	kri_percentiles.ipdrate_percentile,
	kri_scores.ipdrate_score,
	kri_percentiles.tdrate_percentile,
	kri_scores.tdrate_score,
	kri_percentiles.sdrate_percentile,
	kri_scores.sdrate_score,
	kri_percentiles.aerate_percentile,
	kri_scores.aerate_score,
	kri_percentiles.saerate_percentile,
	kri_scores.saerate_score,
	kri_percentiles.mvrate_percentile,
	kri_scores.mvrate_score,
	kri_percentiles.sfrate_percentile,
	kri_scores.sfrate_score,
	kri_percentiles.det_percentile,
	kri_scores.det_score,
	kri_percentiles.sqrate_percentile,
	kri_scores.sqrate_score,
	kri_percentiles.mqrt_percentile,
	kri_scores.mqrt_score,
	kri_enrollment.enrollment_rate,
	kri_enrollment.enrollment_performance
from
	feasibility_import.investigator_reference_ctms_citeline_v inv_ref
left join feasibility_import.ctms_study_sites on
	inv_ref.ctms_site_row_id = ctms_study_sites.site_row_id
left join feasibility_import.ctms_study on
	ctms_study_sites.study_row_id = ctms_study.ctms_study_row_id
left join cra on
	inv_ref.ctms_site_row_id = cra.ctms_site_row_id
left join kri_percentiles on
	inv_ref.ctms_site_row_id = kri_percentiles.ctms_site_row_id
left join kri_scores on
	inv_ref.ctms_site_row_id = kri_scores.ctms_site_row_id
left join kri_enrollment on
	inv_ref.ctms_site_row_id = kri_enrollment.ctms_site_row_id
where
	inv_ref.investigator_id is not null
