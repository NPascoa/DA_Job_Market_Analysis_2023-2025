--10. Top skills for remote jobs

with remote_jobs as (
    SELECT job_id
    FROM job_postings_fact
    WHERE job_title_short='Data Analyst'
    AND job_work_from_home=TRUE
),

total_remote as (
    SELECT count(*) as total_jobs
    FROM remote_jobs
)

SELECT
    skills_dim.skills,
    COUNT(DISTINCT skills_job_dim.job_id) as demand_count,
    ROUND(COUNT(DISTINCT skills_job_dim.job_id) * 100.0 / total_remote.total_jobs,2) as demand_percent
FROM remote_jobs
JOIN skills_job_dim ON remote_jobs.job_id=skills_job_dim.job_id
JOIN skills_dim ON skills_dim.skill_id=skills_job_dim.skill_id
CROSS JOIN total_remote
GROUP BY
    skills_dim.skills,
    total_remote.total_jobs
ORDER BY
    demand_count DESC
LIMIT 10;



