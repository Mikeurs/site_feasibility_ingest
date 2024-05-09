create materialized view feasibility_import.beigene_investigator_kri_v as
select
	inv_ref.*,
	kri.errate as enrollment_rate,
	kri.aerate as non_serious_ae_rate,
	kri.det as data_entry_timelines,
	kri.ipdrate as important_protocol_deviation_rate,
	kri.tdrate as treatment_discontinuation_rate,
	kri.sdrate study_discontinuation_rate,
	kri.saerate as serious_ae_rate,
	kri.mvrate as missed_visit_rate,
	kri.sqrate as system_query_rate,
	kri.mqrt as manual_query_response_time,
	kri.sfrate as screen_failure_rate,
	'etl.user' as etl_by,
	(now() at time zone 'utc') as etl_at
from
	feasibility_import.investigator_reference_ctms_citeline_v inv_ref
left join feasibility_import.kri_xlsx kri on
	inv_ref.ctms_site_row_id = kri.ctms_site_row_id
