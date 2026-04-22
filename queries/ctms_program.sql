SELECT DISTINCT 
src.CL_PGM_ID Program_ID,
pgm.NAME,
pgm.PROG_MCHNSM_CD program_mechanism,
app.X_HSGBU_DESC indication_description,
app.INDICATOR_CD indication,
'etl.user' AS ETL_BY,
SYSDATE AS ETL_AT
FROM S_CL_PTCL_LS src
LEFT JOIN S_CL_PGM_LS pgm ON pgm.ROW_ID = src.CL_PGM_ID
LEFT JOIN S_CL_PGM_APP_LS app ON app.ROW_ID = src.PGM_APPLN_ID
WHERE src.PAR_PTCL_ID is NULL