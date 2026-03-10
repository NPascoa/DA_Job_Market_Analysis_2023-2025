-- 2- What are the skills required for the top-paying data analyst jobs 

--To get the job id for jobs that check all the where conditions
WITH top_paying_jobs AS (
    SELECT
        job_id
    FROM
        job_postings_fact
    WHERE
        job_title_short = 'Data Analyst'
        AND salary_year_avg IS NOT NULL
        AND salary_year_avg >= (
            SELECT
                percentile_cont(0.9)
                WITHIN GROUP (ORDER BY salary_year_avg)
            FROM
                job_postings_fact
            WHERE
                job_title_short = 'Data Analyst'
                AND salary_year_avg IS NOT NULL
        )
),

top_job_count AS (
    SELECT
        COUNT(*) AS total_top_jobs
    FROM
        top_paying_jobs
)

SELECT
    sd.skills,
    COUNT(DISTINCT tp.job_id) AS job_count,
    ROUND(COUNT(DISTINCT tp.job_id)::numeric / tjc.total_top_jobs * 100,2) AS pct_of_top_paying_jobs
--cast to numeric to avoid integer division unexpected results or simply divide by 100.0 instead of just 100
FROM
    top_paying_jobs tp
JOIN skills_job_dim sj ON tp.job_id = sj.job_id
JOIN skills_dim sd ON sj.skill_id = sd.skill_id
CROSS JOIN top_job_count tjc
-- to show the same total_top_jobs value in every row
GROUP BY
    sd.skills,
    tjc.total_top_jobs
HAVING
    COUNT(DISTINCT tp.job_id) > 10
ORDER BY
    pct_of_top_paying_jobs DESC;

