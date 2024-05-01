SELECT 
	tc.trialId AS trial_id
	,tc.trialCountries AS trial_country
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].trial_trialCountries tc 
ORDER BY 1