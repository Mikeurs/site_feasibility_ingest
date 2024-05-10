create or replace procedure feasibility_import.refresh_views()
language plpgsql
as
$$
begin
 execute 'refresh materialized view feasibility_import.investigator_reference_ctms_citeline_v';
 execute 'refresh materialized view feasibility_import.beigene_investigator_kri_v';
 execute 'refresh materialized view feasibility_import.citeline_investigator_metrics_v';
end;
$$;
