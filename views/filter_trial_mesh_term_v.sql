CREATE MATERIALIZED VIEW feasibility_import.filter_trial_mesh_term_v
TABLESPACE pg_default as 
select ftmt.trial_mesh_term
		,ARRAY_AGG(ftmt.trial_id) trial_ids
from feasibility_import.filter_trial_mesh_terms ftmt 
group by ftmt.trial_mesh_term
WITH DATA