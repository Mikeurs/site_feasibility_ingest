with 
cte_inv as(
SELECT 
	[investigatorId] AS investigator_id
	,trialId AS trial_id
FROM [ClinicalAnalytics].[dbo].inv_plannedTrials
UNION
SELECT 
	[investigatorId] AS investigator_id
	,trialId AS trial_id
FROM [ClinicalAnalytics].[dbo].inv_ongoingTrials
UNION
SELECT 
	[investigatorId] AS investigator_id
	,trialId AS trial_id
FROM [ClinicalAnalytics].[dbo].inv_pastTrials
)
SELECT 
	prmdr.trialId AS trial_id
	,prmdr.drugName AS drug_name
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].trial_trialPrimaryDrugsTested prmdr
WHERE prmdr.trialId in (Select distinct trial_id from cte_inv)
ORDER BY 1
