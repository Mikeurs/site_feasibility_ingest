-- SELECT
--     CAST([BEI_Citeline_ID__c] as bigint) AS citeline_investigator_id
-- 	,[FirstName] AS bece_investigator_first_name
-- 	,[LastName] AS bece_investigator_last_name
-- 	,[BEI_Country__c] AS bece_country_code 
-- 	,[URL] AS bece_url
-- 	,'etl.user' AS etl_by
-- 	,GETDATE() AS etl_at
--   FROM [NM_BeCe].[BECE_SF_MP_Accounts_V]
--   ORDER BY CAST([BEI_Citeline_ID__c] as bigint)

  SELECT
	CAST(SUBSTRING(  [BEI_Citeline_ID__c], PATINDEX('%[0-9]%', [BEI_Citeline_ID__c]), LEN([BEI_Citeline_ID__c])) AS bigint) as citeline_investigator_id
	,[FirstName] AS bece_investigator_first_name
	,[LastName] AS bece_investigator_last_name
	,[BEI_Country__c] AS bece_country_code 
	,[URL] AS bece_url
	,'etl.user' AS etl_by
	,GETDATE() AS etl_at
  FROM [NM_BeCe].[BECE_SF_MP_Accounts_V]
 ORDER BY CAST(SUBSTRING(  [BEI_Citeline_ID__c], PATINDEX('%[0-9]%', [BEI_Citeline_ID__c]), LEN([BEI_Citeline_ID__c])) AS bigint)
