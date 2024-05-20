CREATE MATERIALIZED VIEW feasibility_import.filter_trial_patient_segments_v
TABLESPACE pg_default as 
select fttad.trial_patient_segments
		,ARRAY_AGG(fttad.trial_id) trial_ids
from feasibility_import.filter_trial_therapeutic_areas_disease fttad 
group by fttad.trial_patient_segments 
WITH DATA