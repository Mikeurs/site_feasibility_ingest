SELECT  [investigatorId] as investigator_id
      ,[trialId] as trial_id
	  	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].[inv_ongoingTrials]
UNION
SELECT  [investigatorId] as investigator_id
      ,[trialId] as trial_id
	  	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].[inv_pastTrials]
UNION
SELECT  [investigatorId] as investigator_id
      ,[trialId] as trial_id
	  	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].[inv_plannedTrials]
ORDER BY 1