--11. Top skills for no degree jobs

with no_degree_jobs as (
    SELECT DISTINCT job_id
    FROM job_postings_fact
    WHERE job_title_short='Data Analyst'
    AND job_no_degree_mention=TRUE
),

no_degree_job_counts as (
    SELECT
        COUNT(*) as total_no_degree_jobs
    FROM no_degree_jobs
)

SELECT
    skills_dim.skills,
    COUNT(DISTINCT skills_job_dim.job_id) as demand_count,
    ROUND((COUNT(DISTINCT skills_job_dim.job_id)*100.0 / no_degree_job_counts.total_no_degree_jobs),2) as demand_percent
FROM no_degree_jobs
JOIN skills_job_dim ON no_degree_jobs.job_id=skills_job_dim.job_id
JOIN skills_dim ON skills_job_dim.skill_id=skills_dim.skill_id
CROSS JOIN no_degree_job_counts
GROUP BY
    skills_dim.skills,
    no_degree_job_counts.total_no_degree_jobs
ORDER BY demand_count DESC
LIMIT 10



-- How many non degree job postings:
SELECT
    CASE
        WHEN job_no_degree_mention = TRUE THEN 'No degree mentioned'
        ELSE 'Degree mentioned'
    END AS degree_requirement,
    COUNT(DISTINCT job_id) AS job_count
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY job_no_degree_mention;