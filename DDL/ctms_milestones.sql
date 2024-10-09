CREATE TABLE feasibility_import.ctms_milestones (
	milestone_row_id text NULL,
	milestone_level text NULL,
	study_row_id text NULL,
	region_row_id text NULL,
	site_row_id text NULL,
	site_name text NULL,
	actual_dt timestamp NULL,
	baseline_dt timestamp NULL,
	curr_plan_dt timestamp NULL,
	orig_baseline_dt timestamp NULL,
	milestone_tmpl_comments text NULL,
	milestone_tmpl_name text NULL,
	milestone_name text NULL,
	milestone_act_comments text NULL,
	etl_by text NULL,
	etl_at timestamp NULL
)