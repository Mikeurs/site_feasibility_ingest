SELECT distinct
	tsp.trialId AS trial_id
	,tsp.trialSponsorsType AS trial_sponsor_type
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].trial_trialSponsors tsp
ORDER BY 1