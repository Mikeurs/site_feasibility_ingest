CREATE MATERIALIZED VIEW feasibility_import.filter_trial_sponsor_type_v
TABLESPACE pg_default as 
select fts.trial_sponsor_type
		,ARRAY_AGG(fts.trial_id) trial_ids
from feasibility_import.filter_trial_sponsors fts 
group by fts.trial_sponsor_type
WITH DATA