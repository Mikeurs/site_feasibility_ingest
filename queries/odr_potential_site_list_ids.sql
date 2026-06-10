SELECT
cast(investigator_id as STRING) AS investigator_id,
cast(organization_id as STRING) AS organization_id,
cast(trial_id as STRING) AS trial_id,
'etl.user' AS etl_by,
date_format(current_timestamp,'yyyy-MM-dd HH:mm:ss.SSS') AS etl_at
FROM feasibility_gold.potential_site_list_ids_v 