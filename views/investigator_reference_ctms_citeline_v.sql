-- This view requires the fuzzystrmatch extension for the levenshtein function
-- Install in a new database/schema with:
-- CREATE EXTENSION fuzzystrmatch SCHEMA feasibility_import;

create materialized view feasibility_import.investigator_reference_ctms_citeline_v as

-- Clean citeline investigator data
with cite as (
select distinct
	investigator_id as investigatorid,
	case
		when country = 'Hong Kong, S.A.R., China' then UPPER('Hong Kong')
		when country = 'Republic of Korea' then UPPER('Korea')
		when country = 'Republic of Moldova' then UPPER('Moldova, Republic of')
		when country = 'Slovakia' then UPPER('Slovakia (Slovak Republic)')
		when country = 'Taiwan, China' then UPPER('Taiwan')
		else UPPER(country)
	end as country,
	regexp_replace(UPPER(city), '[^[:alnum:]]', ' ', 'g') city,
	regexp_replace(streetaddress, '[^[:alnum:]]', ' ', 'g') streetaddress,
	regexp_replace(UPPER(investigator_last_name), '[^[:alnum:]]', ' ', 'g') investigatorlastname,
	regexp_replace(UPPER(investigator_first_name), '[^[:alnum:]]', ' ', 'g') investigatorfirstname
from 
	feasibility_import.citeline_investigator),

-- Clean CTMS investigator data
ctms_with_id as (
select distinct
	site_row_id,
	case
		when country = 'Russia' then UPPER('Russian Federation')
		else UPPER(country)
	end as country,
	regexp_replace(UPPER(city), '[^[:alnum:]]', ' ', 'g') city,
	regexp_replace(street_address, '[^[:alnum:]]', ' ', 'g') streetaddress,
	regexp_replace(UPPER(pi_lst_name), '[^[:alnum:]]', ' ', 'g') investigatorlastname,
	regexp_replace(UPPER(pi_fst_name), '[^[:alnum:]]', ' ', 'g') investigatorfirstname
from
	feasibility_import.ctms_study_sites),
	
-- Distinct CTMS investigator data (omit row id)
ctms as (
select distinct 
	country,
	city,
	streetaddress,
	investigatorlastname,
	investigatorfirstname
from
	ctms_with_id),
	
-- Join Citeline and CTMS investigator tables by firstname, lastname, country
-- Also calculate levenshtein distance between streetaddress and city
joined as (
select 
	cite.investigatorid,
	cite.investigatorfirstname,
	cite.investigatorlastname,
	cite.country,
	cite.streetaddress as streetaddress_ci,
	ctms.streetaddress as streetaddress_ct,
	feasibility_import.levenshtein(cite.streetaddress, ctms.streetaddress) as streetaddress_ds,
	cite.city as city_ci,
	ctms.city as city_ct,
	feasibility_import.levenshtein(cite.city, ctms.city) as city_ds
from
	ctms
join cite on
	cite.investigatorfirstname = ctms.investigatorfirstname
	and cite.investigatorlastname = ctms.investigatorlastname
	and cite.country = ctms.country),
	
-- Get the top match for each ctms entity based on
-- lowest levenshtein distance
top_matches as (
select
	distinct on
	(investigatorfirstname,
	investigatorlastname,
	country,
	streetaddress_ct,
	city_ct) *
from
	joined
order by
	investigatorfirstname,
	investigatorlastname,
	country,
	streetaddress_ct,
	city_ct,
	city_ds asc,
	streetaddress_ds asc)

-- Join citeline investigator ids to ctms data
select
	ctms_with_id.site_row_id as ctms_site_row_id,
	top_matches.investigatorid as investigator_id,
	ctms_with_id.investigatorlastname as investigator_last_name,
	ctms_with_id.investigatorfirstname as investigator_first_name, 
	ctms_with_id.streetaddress as street_address,
	ctms_with_id.city as city,
	ctms_with_id.country as country
from
	ctms_with_id
left join top_matches on
	ctms_with_id.investigatorlastname = top_matches.investigatorlastname
	and ctms_with_id.investigatorfirstname = top_matches.investigatorfirstname
	and ctms_with_id.country = top_matches.country
	and ctms_with_id.city = top_matches.city_ct
	and ctms_with_id.streetaddress = top_matches.streetaddress_ct
