
CREATE TABLE feasibility_import.citeline_investigator_id_to_trial_id (
	investigator_id BIGINT, 
	trial_id BIGINT, 
	planned_trial BIGINT, 
	ongoing_trial BIGINT, 
	past_trial BIGINT, 
	etl_by TEXT, 
	etl_at TIMESTAMP WITHOUT TIME ZONE
)

