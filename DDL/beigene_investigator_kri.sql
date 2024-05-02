
CREATE TABLE feasibility_import.beigene_investigator_kri (
	ctms_site_row_id TEXT, 
	investigator_id FLOAT(53), 
	investigator_last_name TEXT, 
	investigator_first_name TEXT, 
	street_address TEXT, 
	city TEXT, 
	country TEXT, 
	enrollment_rate FLOAT(53), 
	non_serious_ae_rate FLOAT(53), 
	data_entry_timeliness FLOAT(53), 
	important_protocol_deviation_rate FLOAT(53), 
	mannual_query_response_time FLOAT(53), 
	missed_visit_rate FLOAT(53), 
	seriou_ae_rate FLOAT(53), 
	study_discontinuation_rate FLOAT(53), 
	screen_failure_rate FLOAT(53), 
	system_query_rate FLOAT(53), 
	treatment_discontinuation_rate FLOAT(53), 
	etl_by TEXT, 
	etl_at TIMESTAMP WITHOUT TIME ZONE
)

