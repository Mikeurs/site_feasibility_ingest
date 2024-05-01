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
ORDER BY 1