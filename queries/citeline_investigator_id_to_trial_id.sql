SELECT 
	[investigatorId] AS investigator_id
	,trialId AS trial_id
	,1 AS planned_trial
	,0 AS ongoing_trial
	,0 AS past_trial
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].inv_plannedTrials
UNION
SELECT 
	[investigatorId] AS investigator_id
	,trialId AS trial_id
	,0 AS planned_trial
	,1 AS ongoing_trial
	,0 AS past_trial
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].inv_ongoingTrials
UNION
SELECT 
	[investigatorId] AS investigator_id
	,trialId AS trial_id
	,0 AS planned_trial
	,0 AS ongoing_trial
	,1 AS past_trial
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].inv_pastTrials
ORDER BY 1