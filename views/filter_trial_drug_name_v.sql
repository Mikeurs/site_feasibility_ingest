CREATE MATERIALIZED VIEW feasibility_import.filter_trial_drug_name_v
TABLESPACE pg_default as 
select ftd.drug_name 
		,ARRAY_AGG(ftd.trial_id) trial_ids
from feasibility_import.filter_trial_drugs ftd 
group by ftd.drug_name
WITH DATA