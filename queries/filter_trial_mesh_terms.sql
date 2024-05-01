SELECT DISTINCT
	tmesh.trialId AS trial_id
	,tmesh.trialMeshTerms AS trial_mesh_term
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].trial_trialMeshTerms tmesh
ORDER BY 1