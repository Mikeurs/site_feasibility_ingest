SELECT DISTINCT
    [trialDiseases] AS INDICATION
    ,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].[trial_trialTherapeuticAreas]
ORDER BY 1