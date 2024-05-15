SELECT 
		ta.trialId AS trial_id
		,ta.trialTherapeuticAreas AS trial_therapeutic_areas 
		,ta.trialDiseases AS trial_diseases
		,ta.trialPatientSegments AS trial_patient_segments
		,ta.trialTherapeuticAreasId
		,ta.trialDiseasesId
		,ta.trialPatientSegmentsId
		,'etl.user' AS etl_by
		,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].trial_trialPatientSegments ta
ORDER BY 1