SELECT 
	inv.investigatorId AS investigator_id
	,inv.investigatorLastName+', '+ inv.investigatorFirstName+' '+inv.investigatorMiddleInitial AS investigator_full_name
	,primorg.[organizationName] AS investigator_primary_organization_name
	,il.country AS investigator_country
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
FROM [ClinicalAnalytics].[dbo].inv_panel inv 
LEFT JOIN [ClinicalAnalytics].[dbo].inv_investigatorPrimaryOrganization primorg on inv.investigatorId=primorg.investigatorId
LEFT JOIN [ClinicalAnalytics].[dbo].[inv_investigatorLocation] iL on inv.investigatorId=il.investigatorId
ORDER BY 1