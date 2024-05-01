SELECT DISTINCT
    [trialPhase] AS PHASE
    ,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].[trial_panel]
ORDER BY 1
