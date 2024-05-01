CREATE TABLE feasibility_import.load_control
(
	process_name TEXT PRIMARY KEY,
	load_status bit(1) NOT NULL,
	etl_by TEXT, 
	etl_at TIMESTAMP WITHOUT TIME ZONE
)