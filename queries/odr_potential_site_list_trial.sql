SELECT
trial_id,
trial_phase,
trial_status,
trial_start_date,
enrollment_close_date,
primary_completion_date,
full_completion_date,
date_type,
protocol_id,
therapeutic_area,
disease,
patient_segment,
'etl.user' AS etl_by,
date_format(current_timestamp,'yyyy-MM-dd HH:mm:ss.SSS') AS etl_at
FROM feasibility_gold.potential_site_list_trial 