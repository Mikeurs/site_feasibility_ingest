-- This view requires the tablefunc extension for the crosstab function
-- Install in a new database/schema with:
-- CREATE EXTENSION tablefunc SCHEMA feasibility_import;

CREATE MATERIALIZED VIEW feasibility_import.beigene_investigator_kri_v
TABLESPACE pg_default
AS WITH kri_scores AS (
         SELECT crosstab.ctms_site_row_id,
            crosstab.aerate_score,
            crosstab.det_score,
            crosstab.errate_score,
            crosstab.ipdrate_score,
            crosstab.mqrt_score,
            crosstab.mvrate_score,
            crosstab.saerate_score,
            crosstab.sdrate_score,
            crosstab.sfrate_score,
            crosstab.sqrate_score,
            crosstab.tdrate_score
           FROM feasibility_import.crosstab('select distinct ctms_site_row_id, kriname, NULLIF(score, ''NaN'') from feasibility_import.kri_xlsx order by 1'::text, 'select distinct kriname from feasibility_import.kri_xlsx order by 1'::text) crosstab(ctms_site_row_id text, aerate_score double precision, det_score double precision, errate_score double precision, ipdrate_score double precision, mqrt_score double precision, mvrate_score double precision, saerate_score double precision, sdrate_score double precision, sfrate_score double precision, sqrate_score double precision, tdrate_score double precision)
        ), kri_enrollment AS (
         SELECT DISTINCT kri_xlsx.ctms_site_row_id,
            kri_xlsx.score AS enrollment_performance
           FROM feasibility_import.kri_xlsx
          WHERE kri_xlsx.kriname = 'ERRATE'::text AND kri_xlsx.score IS NOT NULL AND kri_xlsx.score <> 'NaN'::double precision
        ), kri_average AS (
         SELECT kri_xlsx.ctms_site_row_id,
            avg(kri_xlsx.score) AS quality_per_investigator_site
           FROM feasibility_import.kri_xlsx
          WHERE (kri_xlsx.kriname = ANY (ARRAY['MVRATE'::text, 'SDRATE'::text, 'SFRATE'::text, 'IPDRATE'::text, 'TDRATE'::text, 'SAERATE'::text, 'MQRT'::text, 'SQRATE'::text, 'DET'::text])) AND kri_xlsx.score IS NOT NULL AND kri_xlsx.score <> 'NaN'::double precision
          GROUP BY kri_xlsx.ctms_site_row_id
        ), cra AS (
         SELECT DISTINCT ON (ctms_team_members.site_row_id) ctms_team_members.site_row_id AS ctms_site_row_id,
            (ctms_team_members.last_name || ', '::text) || ctms_team_members.fst_name AS cra_name
           FROM feasibility_import.ctms_team_members
          WHERE ctms_team_members.team_level = 'SITE_TEAM'::text AND ctms_team_members.role_nm = 'CRA'::text
          ORDER BY ctms_team_members.site_row_id, ctms_team_members.start_dt DESC
        )
 SELECT inv_ref.ctms_site_row_id,
    inv_ref.investigator_id,
    (ctms_study_sites.pi_lst_name || ', '::text) || ctms_study_sites.pi_fst_name AS investigator_full_name,
    ctms_study_sites.country,
    ctms_study.study_num AS study,
    ctms_study.study_indc_icd9 AS indication,
    ctms_study.portfolio,
    ctms_study.program,
    ctms_study.study_phase AS phase,
    cra.cra_name,
    ctms_study_sites.pi_email AS investigator_email,
    ctms_study_sites.site_name,
    ctms_study_sites.study_site_num AS site_number,
    kri_average.quality_per_investigator_site,
    kri_scores.ipdrate_score,
    kri_scores.tdrate_score,
    kri_scores.sdrate_score,
    kri_scores.aerate_score,
    kri_scores.saerate_score,
    kri_scores.mvrate_score,
    kri_scores.sfrate_score,
    kri_scores.det_score,
    kri_scores.sqrate_score,
    kri_scores.mqrt_score,
    kri_enrollment.enrollment_performance,
	bece_sf_mp_accounts.bece_url
   FROM feasibility_import.investigator_reference_ctms_citeline_v inv_ref
     LEFT JOIN feasibility_import.ctms_study_sites ON inv_ref.ctms_site_row_id = ctms_study_sites.site_row_id
     LEFT JOIN feasibility_import.ctms_study ON ctms_study_sites.study_row_id = ctms_study.ctms_study_row_id
     LEFT JOIN cra ON inv_ref.ctms_site_row_id = cra.ctms_site_row_id
     LEFT JOIN kri_scores ON inv_ref.ctms_site_row_id = kri_scores.ctms_site_row_id
     LEFT JOIN kri_enrollment ON inv_ref.ctms_site_row_id = kri_enrollment.ctms_site_row_id
     LEFT JOIN kri_average ON inv_ref.ctms_site_row_id = kri_average.ctms_site_row_id
	 LEFT JOIN feasibility_import.bece_sf_mp_accounts ON inv_ref.investigator_id = bece_sf_mp_accounts.citeline_investigator_id
  WHERE inv_ref.investigator_id IS NOT NULL
WITH DATA;

-- View indexes:
CREATE INDEX ix_kri_v_investigator_full_name ON feasibility_import.beigene_investigator_kri_v USING btree (investigator_full_name);
CREATE INDEX ix_kri_v_investigator_id ON feasibility_import.beigene_investigator_kri_v USING btree (investigator_id);
