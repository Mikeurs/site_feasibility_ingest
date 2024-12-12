CREATE MATERIALIZED VIEW feasibility_import.citeline_investigator_metrics_v
TABLESPACE pg_default
AS WITH quality_per_site AS (
         SELECT inv_ref.ctms_site_row_id,
            inv_ref.investigator_id,
            kri.kriname,
            kri.score
           FROM feasibility_import.investigator_reference_ctms_citeline_v inv_ref
             JOIN feasibility_import.kri_xlsx kri ON inv_ref.ctms_site_row_id = kri.ctms_site_row_id
          WHERE inv_ref.investigator_id IS NOT NULL AND (kri.kriname = ANY (ARRAY['DET'::text, 'IPDRATE'::text, 'MQRT'::text, 'MVRATE'::text, 'SAERATE'::text, 'SDRATE'::text, 'SFRATE'::text, 'SQRATE'::text, 'TDRATE'::text])) AND kri.score IS NOT NULL AND kri.score <> 'NaN'::double precision
        ), quality_per_inv AS (
         SELECT quality_per_site.investigator_id,
            avg(quality_per_site.score) AS quality_per_investigator
           FROM quality_per_site
          GROUP BY quality_per_site.investigator_id
        ), enrollment_per_site AS (
         SELECT inv_ref.ctms_site_row_id,
            inv_ref.investigator_id,
            kri.score
           FROM feasibility_import.investigator_reference_ctms_citeline_v inv_ref
             JOIN feasibility_import.kri_xlsx kri ON inv_ref.ctms_site_row_id = kri.ctms_site_row_id
          WHERE inv_ref.investigator_id IS NOT NULL AND kri.kriname = 'ERRATE'::text AND kri.score IS NOT NULL AND kri.score <> 'NaN'::double precision
        ), enrollment_per_inv AS (
         SELECT enrollment_per_site.investigator_id,
            avg(enrollment_per_site.score) AS enrollment_per_investigator
           FROM enrollment_per_site
          GROUP BY enrollment_per_site.investigator_id
        ), matched_inv AS (
         SELECT DISTINCT investigator_reference_ctms_citeline_v.investigator_id,
            'Y'::text AS matched
           FROM feasibility_import.investigator_reference_ctms_citeline_v
          WHERE investigator_reference_ctms_citeline_v.investigator_id IS NOT NULL
        ), beigene_trials AS (
         SELECT inv_ref.investigator_id,
            count(DISTINCT inv_ref.ctms_site_row_id) AS total_beigene_trials_per_investigator
           FROM feasibility_import.investigator_reference_ctms_citeline_v inv_ref
          GROUP BY inv_ref.investigator_id
        )
 SELECT ci.investigator_id,
    ci.investigator_full_name,
    ci.city,
    ci.state,
    ci.country,
    ci.postal_code,
    ci.email_addresses,
    ci.phone_numbers,
    ci.all_affiliated_site,
    ci.primary_organization_name,
    ci.primary_organization_id,
    ci.total_ongoing_trials,
    ci.total_past_trials,
    ci.total_planned_trials,
    ci.total_trials,
    ci.total_trials_phase_i_ii,
    ci.total_trials_phase_ii_iii,
    ci.total_trials_phase_iii,
    ci.total_trials_phase_iii_iv,
    ci.total_trials_phase_iv,
    ci.regulatory_actions,
    ci.investigator_specialties,
    ci.investigator_disease_tier,
    ci.trial_drugs,
    COALESCE(matched_inv.matched, 'N'::text) AS matched_internal_investigator,
    quality_per_inv.quality_per_investigator,
    enrollment_per_inv.enrollment_per_investigator,
    beigene_trials.total_beigene_trials_per_investigator,
	bece_sf_mp_accounts.bece_url
   FROM feasibility_import.citeline_investigator ci
     LEFT JOIN matched_inv ON ci.investigator_id = matched_inv.investigator_id
     LEFT JOIN quality_per_inv ON ci.investigator_id = quality_per_inv.investigator_id
     LEFT JOIN enrollment_per_inv ON ci.investigator_id = enrollment_per_inv.investigator_id
     LEFT JOIN beigene_trials ON ci.investigator_id = beigene_trials.investigator_id
	 LEFT JOIN feasibility_import.bece_sf_mp_accounts ON ci.investigator_id = bece_sf_mp_accounts.citeline_investigator_id
WITH DATA;

-- View indexes:
CREATE INDEX ix_investigator_metrics_v_country ON feasibility_import.citeline_investigator_metrics_v USING btree (country);
CREATE INDEX ix_investigator_metrics_v_investigator_id ON feasibility_import.citeline_investigator_metrics_v USING btree (investigator_id);