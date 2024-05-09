WITH cte_reg_act AS (
SELECT investigatorId,
		STRING_AGG(coalesce(action, '')+ CAST(date as varchar), '; ') AS regulatory_actions
FROM inv_investigatorRegulatoryActionHistory
GROUP BY investigatorId
),
trial_drugs AS (
SELECT 
	prmdr.trialId AS trial_id
	,prmdr.drugName AS drug_name
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].trial_trialPrimaryDrugsTested prmdr
UNION 
SELECT 
	othdr.trialId AS trial_id
	,othdr.drugName AS drug_name
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].trial_trialOtherDrugsTested othdr
),
inv_trials AS (SELECT 
	[investigatorId] AS investigator_id
	,trialId AS trial_id
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].inv_plannedTrials
UNION
SELECT 
	[investigatorId] AS investigator_id
	,trialId AS trial_id
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].inv_ongoingTrials
UNION
SELECT 
	[investigatorId] AS investigator_id
	,trialId AS trial_id
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].inv_pastTrials
),
cte_inv_spec AS (
SELECT investigatorId,
		STRING_AGG([investigatorSpecialties], '; ') AS investigator_specialties
FROM [ClinicalAnalytics].[dbo].[inv_investigatorSpecialties]
GROUP BY investigatorId
),
cte_inv_tier AS (
SELECT investigatorId,
		STRING_AGG(concat(name+' -'+' ',tier), '; ') AS investigator_disease_tier
FROM [ClinicalAnalytics].[dbo].[inv_investigatorDiseaseTiers]
GROUP BY investigatorId
),
cte_past_trials AS(
SELECT
	ph_all.investigatorId
	,phI_II.total_trials_phase_I_II
	,phII_III.total_trials_phase_II_III
	,phIII.total_trials_phase_III
	,phIII_IV.total_trials_phase_III_IV
	,phIV.total_trials_phase_IV
FROM (SELECT [investigatorId],
			count(distinct trialId) AS total_past_trials
	 FROM inv_pastTrials
	 GROUP BY [investigatorId] ) ph_all
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_I_II
FROM inv_pastTrials
WHERE phase in ('I','I/II')
GROUP BY [investigatorId] ) phI_II on ph_all.investigatorId = phI_II.investigatorId
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_II_III
FROM inv_pastTrials
WHERE phase in ('II','II/III')
GROUP BY [investigatorId]) phII_III on ph_all.investigatorId = phII_III.investigatorId 
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_III
FROM inv_pastTrials
WHERE phase in ('III')
GROUP BY [investigatorId]) phIII on ph_all.investigatorId = phIII.investigatorId 
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_III_IV
FROM inv_pastTrials
WHERE phase in ('III', 'III/IV')
GROUP BY [investigatorId]) phIII_IV on ph_all.investigatorId = phIII_IV.investigatorId 
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_IV
FROM inv_pastTrials
WHERE phase in ('IV')
GROUP BY [investigatorId]) phIV on ph_all.investigatorId = phIV.investigatorId 
),
cte_ongoing_trails AS (
SELECT
	ph_all.investigatorId
	,phI_II.total_trials_phase_I_II
	,phII_III.total_trials_phase_II_III
	,phIII.total_trials_phase_III
	,phIII_IV.total_trials_phase_III_IV
	,phIV.total_trials_phase_IV
FROM (SELECT [investigatorId],
			count(distinct trialId) AS total_ongoing_trials
	 FROM inv_ongoingTrials
	 GROUP BY [investigatorId] ) ph_all
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_I_II
FROM inv_ongoingTrials
WHERE phase in ('I','I/II')
GROUP BY [investigatorId] ) phI_II on ph_all.investigatorId = phI_II.investigatorId
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_II_III
FROM inv_ongoingTrials
WHERE phase in ('II','II/III')
GROUP BY [investigatorId]) phII_III on ph_all.investigatorId = phII_III.investigatorId 
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_III
FROM inv_ongoingTrials
WHERE phase in ('III')
GROUP BY [investigatorId]) phIII on ph_all.investigatorId = phIII.investigatorId 
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_III_IV
FROM inv_ongoingTrials
WHERE phase in ('III', 'III/IV')
GROUP BY [investigatorId]) phIII_IV on ph_all.investigatorId = phIII_IV.investigatorId 
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_IV
FROM inv_ongoingTrials
WHERE phase in ('IV')
GROUP BY [investigatorId]) phIV on ph_all.investigatorId = phIV.investigatorId 
),
cte_plannedTrials AS (
SELECT
	ph_all.investigatorId
	,phI_II.total_trials_phase_I_II
	,phII_III.total_trials_phase_II_III
	,phIII.total_trials_phase_III
	,phIII_IV.total_trials_phase_III_IV
	,phIV.total_trials_phase_IV
FROM (SELECT [investigatorId],
			count(distinct trialId) AS total_planned_trials
	 FROM inv_plannedTrials
	 GROUP BY [investigatorId] ) ph_all
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_I_II
FROM inv_plannedTrials
WHERE phase in ('I','I/II')
GROUP BY [investigatorId] ) phI_II on ph_all.investigatorId = phI_II.investigatorId
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_II_III
FROM inv_plannedTrials
WHERE phase in ('II','II/III')
GROUP BY [investigatorId]) phII_III on ph_all.investigatorId = phII_III.investigatorId 
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_III
FROM inv_plannedTrials
WHERE phase in ('III')
GROUP BY [investigatorId]) phIII on ph_all.investigatorId = phIII.investigatorId 
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_III_IV
FROM inv_plannedTrials
WHERE phase in ('III', 'III/IV')
GROUP BY [investigatorId]) phIII_IV on ph_all.investigatorId = phIII_IV.investigatorId 
LEFT JOIN (
SELECT  [investigatorId]
		,count(distinct trialId) AS total_trials_phase_IV
FROM inv_plannedTrials
WHERE phase in ('IV')
GROUP BY [investigatorId]) phIV on ph_all.investigatorId = phIV.investigatorId 
--ORDER BY 1
),
cte_total_trials AS (
SELECT
	inv.investigatorId
	,plan_all.total_planned_trials
	,ongo_all.total_ongoing_trials
	,past_all.total_past_trials
	,SUM(coalesce(plan_all.total_planned_trials ,0)+coalesce(ongo_all.total_ongoing_trials ,0)+coalesce(past_all.total_past_trials ,0)) OVER(PARTITION BY inv.investigatorId) AS total_trials
FROM inv_panel inv
LEFT JOIN (SELECT [investigatorId],
			count(distinct trialId) AS total_planned_trials
	 FROM inv_plannedTrials
	 GROUP BY [investigatorId] ) plan_all on inv.investigatorId = plan_all.investigatorId
LEFT JOIN (SELECT [investigatorId],
			count(distinct trialId) AS total_ongoing_trials
	 FROM inv_ongoingTrials
	 GROUP BY [investigatorId] ) ongo_all on inv.investigatorId = ongo_all.investigatorId
LEFT JOIN (SELECT [investigatorId],
			count(distinct trialId) AS total_past_trials
	 FROM inv_pastTrials
	 GROUP BY [investigatorId] 
	 ) past_all on inv.investigatorId = past_all.investigatorId
)
SELECT 
	inv.[investigatorId] AS investigator_id
	,inv.investigatorFirstName as investigator_first_name
	,inv.investigatorLastName as investigator_last_name
	,inv.investigatorLastName+', '+ inv.investigatorFirstName+' '+inv.investigatorMiddleInitial AS investigator_full_name
	,il.city
	,il.state
	,il.country
	,il.postCode AS postal_code
	,il.streetAddress as streetaddress
	,iemail.email_addresses
	,iphone.phone_numbers
	,orgp.all_affiliated_site
	,primorg.[organizationName] AS primary_organization_name
	,primorg.[organizationId] AS primary_organization_id
	,cte_total_trials.total_ongoing_trials
	,cte_total_trials.total_past_trials
	,cte_total_trials.total_planned_trials
	,cte_total_trials.total_trials
	,tot_phases.total_trials_phase_I_II
	,tot_phases.total_trials_phase_II_III
	,tot_phases.total_trials_phase_III
	,tot_phases.total_trials_phase_III_IV
	,tot_phases.total_trials_phase_IV
	,cte_reg_act.regulatory_actions
	,cte_inv_spec.investigator_specialties
	,cte_inv_tier.investigator_disease_tier
	,trial_drug.trial_drugs
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM inv_panel inv
LEFT JOIN [dbo].[inv_investigatorLocation] iL on inv.investigatorId=il.investigatorId
LEFT JOIN (SELECT investigatorId,
		STRING_AGG(investigatorEmails,'; ') AS email_addresses
		FROM [dbo].[inv_investigatorEmails]
		GROUP BY investigatorId) iemail on inv.investigatorId=iemail.investigatorId
LEFT JOIN (SELECT investigatorId,
		STRING_AGG([investigatorPhoneNumbers],'; ') AS phone_numbers
		FROM [dbo].[inv_investigatorPhoneNumbers]
		GROUP BY investigatorId) iphone on inv.investigatorId=iphone.investigatorId
LEFT JOIN (SELECT investigatorId,
		STRING_AGG(CAST([organizationName] as nvarchar(MAX)),'; ') AS all_affiliated_site
		FROM [dbo].[inv_investigatorAllAffiliatedOrganizationIds] afids
		JOIN [dbo].[org_panel] org on afids.investigatorAllAffiliatedOrganizationIds = org.organizationId
		GROUP BY investigatorId) orgp on inv.investigatorId=orgp.investigatorId
LEFT JOIN inv_investigatorPrimaryOrganization primorg on inv.investigatorId=primorg.investigatorId
LEFT JOIN cte_total_trials on inv.investigatorId=cte_total_trials.investigatorId 
LEFT JOIN cte_reg_act on inv.investigatorId=cte_reg_act.investigatorId
LEFT JOIN cte_inv_spec on inv.investigatorId=cte_inv_spec.investigatorId
LEFT JOIN cte_inv_tier on inv.investigatorId=cte_inv_tier.investigatorId
LEFT JOIN (SELECT c1.investigator_id
		,STRING_AGG(CAST(c1.drug_name AS varchar(MAX)), '; ') AS trial_drugs
		FROM (
		SELECT	DISTINCT 
				inv_trials.investigator_id
				,trial_drugs.drug_name
		FROM inv_trials
		LEFT JOIN trial_drugs on inv_trials.trial_id=trial_drugs.trial_id
			) c1 
			GROUP BY c1.investigator_id)  AS trial_drug on inv.investigatorId=trial_drug.investigator_id
LEFT JOIN (SELECT inv.investigatorId,
		sum(coalesce(CTE_past.total_trials_phase_I_II,0)+coalesce(CTE_ongo.total_trials_phase_I_II,0)+coalesce(CTE_plan.total_trials_phase_I_II,0)) total_trials_phase_I_II,
		sum(coalesce(CTE_past.total_trials_phase_II_III,0)+coalesce(CTE_ongo.total_trials_phase_II_III,0)+coalesce(CTE_plan.total_trials_phase_II_III,0)) total_trials_phase_II_III,
		sum(coalesce(CTE_past.total_trials_phase_III,0)+coalesce(CTE_ongo.total_trials_phase_III,0)+coalesce(CTE_plan.total_trials_phase_III,0)) total_trials_phase_III,
		sum(coalesce(CTE_past.total_trials_phase_III_IV,0)+coalesce(CTE_ongo.total_trials_phase_III_IV,0)+coalesce(CTE_plan.total_trials_phase_III_IV,0)) total_trials_phase_III_IV,
		sum(coalesce(CTE_past.total_trials_phase_IV,0)+coalesce(CTE_ongo.total_trials_phase_IV,0)+coalesce(CTE_plan.total_trials_phase_IV,0)) total_trials_phase_IV
FROM inv_panel inv
LEFT JOIN cte_past_trials CTE_past on CTE_past.investigatorId=inv.investigatorId
LEFT JOIN cte_ongoing_trails CTE_ongo on CTE_ongo.investigatorId=inv.investigatorId
LEFT JOIN cte_plannedTrials CTE_plan on CTE_plan.investigatorId=inv.investigatorId
GROUP BY inv.investigatorId) tot_phases on tot_phases.investigatorId=inv.investigatorId
order by 1