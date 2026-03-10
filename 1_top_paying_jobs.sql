--1- What are the top-paying data analyst jobs?**

-- Identify the top 10 highest-paying Data Analyst roles.
-- Focuses on job postings with specified salaries.
-- Goal: Highlight the top-paying opportunities for Data Analysts, 

-- To get the median to display in the final select query:
with median_cte as(
 SELECT 
        percentile_cont(0.5) WITHIN GROUP (ORDER BY salary_year_avg) AS median_salary
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
    AND salary_year_avg IS NOT NULL
)

SELECT
	job_id,
	job_title,
	job_location,
	job_schedule_type,
	salary_year_avg,
    median_salary,
	job_posted_date,
	job_work_from_home as remote_work,
	name AS company_name
FROM
	job_postings_fact
LEFT JOIN company_dim ON job_postings_fact.company_id = company_dim.company_id
-- to bring the company names
CROSS JOIN median_cte
-- we only want the same results
WHERE
	job_title_short = 'Data Analyst'
	AND salary_year_avg IS NOT NULL
ORDER BY
	salary_year_avg DESC 
LIMIT 10


