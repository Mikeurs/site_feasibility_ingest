CREATE OR REPLACE PROCEDURE feasibility_import.refresh_views()
 LANGUAGE plpgsql
AS $procedure$
begin
 execute 'refresh materialized view feasibility_import.investigator_reference_ctms_citeline_v';
 execute 'refresh materialized view feasibility_import.beigene_investigator_kri_v';
 execute 'refresh materialized view feasibility_import.citeline_investigator_metrics_v';
 execute 'refresh materialized view feasibility_import.filter_investigator_country_v';
 execute 'refresh materialized view feasibility_import.filter_trial_diseases_v';
 execute 'refresh materialized view feasibility_import.filter_trial_drug_name_v';
 execute 'refresh materialized view feasibility_import.filter_trial_mesh_term_v';
 execute 'refresh materialized view feasibility_import.filter_trial_patient_segments_v';
 execute 'refresh materialized view feasibility_import.filter_trial_sponsor_type_v';
 execute 'refresh materialized view feasibility_import.filter_trial_therapeutic_areas_v';
 execute 'refresh materialized view feasibility_import.filter_trialphase_v';
 execute 'refresh materialized view feasibility_import.filter_trialstatus_v';
 execute 'refresh materialized view feasibility_import.site_activation_schedule_v';
end;
$procedure$
;