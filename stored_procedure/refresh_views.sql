create or replace procedure refresh_views()
language plpgsql
as
$$
begin
 execute 'refresh materialized view feasibility_import.beigene_investigator_kri_v';
 execute 'refresh materialized view feasibility_import.citeline_investigator_metrics_v';
end;
$$;