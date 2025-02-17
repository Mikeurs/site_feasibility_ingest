CREATE MATERIALIZED VIEW feasibility_import.site_activation_schedule_v
TABLESPACE pg_default
AS
select 
css.site_row_id
,cs.study_num as study
,cs.ctms_study_row_id 
,cs.study_status 
,cs.program
,cs.portfolio as therapy_area
,cs.study_indc_icd9 as indication
,cs.study_phase
,cr.region_name
,css.study_site_num
,css.study_site_status 
,css.site_init_dt 
,mile.actual_dt
,case when min(css.site_init_dt ) OVER (PARTITION BY cs.study_num, cr.region_name) > min(mile.actual_dt) OVER (PARTITION BY cs.study_num, cr.region_name) 
		then min(mile.actual_dt) OVER (PARTITION BY cs.study_num, cr.region_name) else min(css.site_init_dt ) OVER (PARTITION BY cs.study_num, cr.region_name) end as first_site_initiated_date
, case when css.site_init_dt > mile.actual_dt then mile.actual_dt::date else css.site_init_dt::date end
	- 
	case when min(css.site_init_dt ) OVER (PARTITION BY cs.study_num, cr.region_name) > min(mile.actual_dt) OVER (PARTITION BY cs.study_num, cr.region_name) 
		then min(mile.actual_dt::date) OVER (PARTITION BY cs.study_num, cr.region_name) else min(css.site_init_dt::date) OVER (PARTITION BY cs.study_num, cr.region_name) end as first_site_init_vs_region_days
, (case when css.site_init_dt > mile.actual_dt then mile.actual_dt::date else css.site_init_dt::date end
	- 
	case when min(css.site_init_dt ) OVER (PARTITION BY cs.study_num, cr.region_name) > min(mile.actual_dt) OVER (PARTITION BY cs.study_num, cr.region_name) 
		then min(mile.actual_dt::date) OVER (PARTITION BY cs.study_num, cr.region_name) else min(css.site_init_dt::date) OVER (PARTITION BY cs.study_num, cr.region_name) end)/30.4375 as first_site_init_vs_region_months
from feasibility_import.ctms_study_sites css 
left join feasibility_import.ctms_study cs on css.study_row_id = cs.ctms_study_row_id
left join feasibility_import.ctms_regions cr on css.region_row_id = cr.ctms_region_row_id
left join (select 
ms.site_row_id 
,ms.actual_dt 
from feasibility_import.ctms_milestones ms
where ms.milestone_name ='Site Activation Date'
and ms.milestone_level ='SITE_MILESTONE')mile on css.site_row_id = mile.site_row_id
order by cs.study_num, cr.region_name, css.site_init_dt 