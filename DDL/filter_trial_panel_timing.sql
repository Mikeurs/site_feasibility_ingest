
CREATE TABLE feasibility_import.filter_trial_panel_timing (
	trial_id BIGINT, 
	trialPhase TEXT, 
	trialStatus TEXT, 
	anticipatedTrialStartDate TIMESTAMP WITHOUT TIME ZONE, 
	anticipatedPrimaryCompletionDate TIMESTAMP WITHOUT TIME ZONE, 
	anticipatedEnrollmentPeriodCloseDate TIMESTAMP WITHOUT TIME ZONE, 
	etl_by TEXT, 
	etl_at TIMESTAMP WITHOUT TIME ZONE
)

