SELECT 
investigator_name,
investigator_id,
specialty,
investigator_email,
investigator_phone,
institution_id,
institution_name,
institution_country,
institution_city,
institution_address,
institution_type,
affiliation_between_investigator_and_site,
institution_has_worked_with_beone_trials,
investigator_has_worked_with_beone_trials,
'etl.user' AS etl_by,
date_format(current_timestamp,'yyyy-MM-dd HH:mm:ss.SSS') AS etl_at
FROM dev_rd_odr.feasibility_gold.potential_site_list