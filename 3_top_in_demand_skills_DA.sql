/**Question: What are the most in-demand skills for data analysts?**
*/

WITH da_jobs AS (
    SELECT job_id
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
),

skill_demand AS (
    SELECT
        sd.skills,
        COUNT(sjd.job_id) AS demand_count
    FROM skills_job_dim sjd
    JOIN da_jobs dj ON sjd.job_id = dj.job_id
    JOIN skills_dim sd ON sjd.skill_id = sd.skill_id
    GROUP BY sd.skills
    --HAVING COUNT(sjd.job_id)>10
)

SELECT
    skills,
    demand_count,
    ROUND(
        demand_count * 100.0 / (SELECT COUNT(*) FROM da_jobs),
        2
    ) AS demand_percentage
FROM skill_demand
ORDER BY demand_count DESC;

--Skills appearing in fewer than 5% of postings were considered niche and arent central to the discussion.

