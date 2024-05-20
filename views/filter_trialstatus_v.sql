CREATE MATERIALIZED VIEW feasibility_import.filter_trialstatus_v
TABLESPACE pg_default as 
select ftpt.trialstatus
		,ARRAY_AGG(ftpt.trial_id) trial_ids
from feasibility_import.filter_trial_panel_timing ftpt 
group by ftpt.trialstatus
WITH DATA