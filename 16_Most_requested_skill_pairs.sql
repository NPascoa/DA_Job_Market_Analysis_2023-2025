--16. SKill pair analysis

WITH filtered_jobs AS (
    SELECT job_id
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
),

total_jobs as (
    SELECT COUNT(*) AS total
    from filtered_jobs
),

skill_pairs AS (
    SELECT
        s1.job_id,
        s1.skill_id AS skill_1,
        s2.skill_id AS skill_2
    FROM skills_job_dim s1
    JOIN skills_job_dim s2
        ON s1.job_id = s2.job_id
       AND s1.skill_id < s2.skill_id
    JOIN filtered_jobs fj
        ON s1.job_id = fj.job_id
)

SELECT
    sd1.skills AS skill_1,
    sd2.skills AS skill_2,
    COUNT(*) AS pair_count,
    ROUND(100.0 * COUNT(*)/total_jobs.total,2) as percentage
FROM skill_pairs sp
JOIN skills_dim sd1 ON sp.skill_1 = sd1.skill_id
JOIN skills_dim sd2 ON sp.skill_2 = sd2.skill_id
CROSS JOIN total_jobs
WHERE sd1.skills <> sd2.skills 
GROUP BY sd1.skills, sd2.skills,total_jobs.total
ORDER BY pair_count DESC
LIMIT 20;

