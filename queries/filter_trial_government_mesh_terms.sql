SELECT 
	tgmesh.trialId  AS trial_id
	,tgmesh.trialCtGovMeshTerms AS trial_ct_gov_mesh_term
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].trial_trialCtGovMeshTerms tgmesh
ORDER BY 1