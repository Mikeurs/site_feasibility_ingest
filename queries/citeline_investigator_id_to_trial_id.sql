SELECT 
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
ORDER BY 1