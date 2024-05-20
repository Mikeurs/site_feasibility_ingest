CREATE MATERIALIZED VIEW feasibility_import.filter_investigator_country_v
TABLESPACE pg_default as 
select fi.investigator_country
		,ARRAY_AGG(fi.investigator_id)
from feasibility_import.filter_investigators fi 
group by fi.investigator_country
WITH DATA