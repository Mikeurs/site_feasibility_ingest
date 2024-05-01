SELECT 
	tr.trialId AS trial_id
	,tr.trialRegions AS trial_region
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].trial_trialRegions tr 
ORDER BY 1