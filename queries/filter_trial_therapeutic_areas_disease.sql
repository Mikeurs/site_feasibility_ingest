SELECT 
		ta.trialId AS trial_id
		,CAST(ta.trialTherapeuticAreasId AS varchar)+ ' - ' +ta.trialTherapeuticAreas AS trial_therapeutic_areas 
		,CAST(ta.trialDiseasesId AS varchar)+ ' - ' +ta.trialDiseases AS trial_diseases
		,'etl.user' AS etl_by
		,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].trial_trialTherapeuticAreas ta
ORDER BY 1