CREATE MATERIALIZED VIEW feasibility_import.filter_trial_diseases_v
TABLESPACE pg_default as 
select fttad.trial_diseases 
		,ARRAY_AGG(fttad.trial_id) trial_ids
from feasibility_import.filter_trial_therapeutic_areas_disease fttad 
group by fttad.trial_diseases 
WITH DATA