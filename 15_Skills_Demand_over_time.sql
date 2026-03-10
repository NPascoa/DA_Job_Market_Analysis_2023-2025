--15. SKills demand over time


--total jov posting per month
WITH monthly_total AS (
    SELECT
        DATE_TRUNC('month', job_postings_fact.job_posted_date)::date AS month,
        COUNT(DISTINCT job_postings_fact.job_id) AS total_jobs
    FROM job_postings_fact
    WHERE job_postings_fact.job_title_short = 'Data Analyst'
    AND job_postings_fact.job_posted_date IS NOT NULL
    GROUP BY
        DATE_TRUNC('month', job_postings_fact.job_posted_date)::date
),

--total skill per month
monthly_skill AS (
    SELECT
        DATE_TRUNC('month', job_postings_fact.job_posted_date)::date AS month,
        skills_dim.skills,
        COUNT(DISTINCT job_postings_fact.job_id) AS skill_jobs
        --the joining can create multiple jobs per month by skill
    FROM job_postings_fact
    JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    JOIN skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE job_postings_fact.job_title_short = 'Data Analyst'
    AND job_postings_fact.job_posted_date IS NOT NULL
    AND skills_dim.skills IN (
            'sql',
            'python',
            'excel',
            'power bi',
            'tableau',
            'r'
      )
    GROUP BY
        DATE_TRUNC('month', job_postings_fact.job_posted_date)::date,
        skills_dim.skills
)

SELECT
    monthly_skill.month,
    monthly_skill.skills,
    monthly_skill.skill_jobs,
    monthly_total.total_jobs,
    ROUND(
        100.0 * monthly_skill.skill_jobs / monthly_total.total_jobs,
        2
    ) AS skill_percent
FROM monthly_skill
JOIN monthly_total ON monthly_skill.month = monthly_total.month
ORDER BY
    monthly_skill.month,
    monthly_skill.skills;