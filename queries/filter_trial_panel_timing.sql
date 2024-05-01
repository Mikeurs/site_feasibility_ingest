SELECT 
	tri.trialId AS trial_id
	,tri.trialPhase
	,tri.trialStatus
	,trialT.anticipatedTrialStartDate
	,trialT.anticipatedPrimaryCompletionDate
	,trialT.anticipatedEnrollmentPeriodCloseDate
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].trial_panel tri
LEFT JOIN [ClinicalAnalytics].[dbo].trial_trialTiming trialT on trialT.trialId = tri.trialId
ORDER BY 1