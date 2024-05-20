CREATE MATERIALIZED VIEW feasibility_import.filter_trialphase_v
TABLESPACE pg_default as 
select ftpt.trialphase 
		,ARRAY_AGG(ftpt.trial_id) trial_ids
from feasibility_import.filter_trial_panel_timing ftpt 
group by ftpt.trialphase
WITH DATA