
CREATE TABLE feasibility_import.filter_trial_therapeutic_areas_disease (
	trial_id BIGINT, 
	trial_therapeutic_areas TEXT, 
	trial_diseases TEXT, 
	trial_patient_segments TEXT, 
	trialTherapeuticAreasId BIGINT, 
	trialDiseasesId BIGINT, 
	trialPatientSegmentsId BIGINT, 
	etl_by TEXT, 
	etl_at TIMESTAMP WITHOUT TIME ZONE
)

