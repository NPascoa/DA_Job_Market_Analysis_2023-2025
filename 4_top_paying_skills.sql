/**Answer: What are the top skills based on salary?** 
**/

WITH total_jobs AS (
    SELECT COUNT(DISTINCT job_id) AS total_count
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
),

salary_baseline AS (
    SELECT AVG(salary_year_avg) AS overall_avg
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
    AND salary_year_avg IS NOT NULL
),

skill_demand AS (
    SELECT
        s.skill_id,
        s.skills,
        COUNT(DISTINCT j.job_id) AS demand_count
    FROM job_postings_fact j
    JOIN skills_job_dim sj ON j.job_id = sj.job_id
    JOIN skills_dim s ON sj.skill_id = s.skill_id
    WHERE j.job_title_short = 'Data Analyst'
    GROUP BY s.skill_id, s.skills
),

skill_salary AS (
    SELECT
        s.skill_id,
        COUNT(j.job_id) AS salary_count,
        AVG(j.salary_year_avg) AS avg_salary,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_year_avg) AS median_salary
    FROM job_postings_fact j
    JOIN skills_job_dim sj ON j.job_id = sj.job_id
    JOIN skills_dim s ON sj.skill_id = s.skill_id
    WHERE j.job_title_short = 'Data Analyst'
    AND j.salary_year_avg IS NOT NULL
    GROUP BY s.skill_id
    HAVING COUNT(j.job_id) >= 30
    --Chose this limit as a statistical principle - Central Limit Theorem
)

SELECT
    sd.skills,
    sd.demand_count,
    ROUND(sd.demand_count * 100.0 / (SELECT total_count FROM total_jobs), 2) AS demand_percent,
    ss.salary_count,
    ROUND(ss.avg_salary,0) AS avg_salary,
    ss.median_salary,
    ROUND(ss.avg_salary - (SELECT overall_avg FROM salary_baseline),0) AS salary_uplift
FROM skill_demand sd
JOIN skill_salary ss ON sd.skill_id = ss.skill_id
ORDER BY salary_uplift DESC;
--ORDER BY demand_percent DESC;


-- Check duplicates
SELECT skills, COUNT(*)
FROM skills_dim
GROUP BY skills
HAVING COUNT(*) > 1
ORDER BY COUNT(*) DESC;


-- to see the skills with the lower salary uplift but with high demand:


WITH total_jobs AS (
    SELECT COUNT(DISTINCT job_id) AS total_count
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
),

salary_baseline AS (
    SELECT AVG(salary_year_avg) AS overall_avg
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
    AND salary_year_avg IS NOT NULL
),

skill_demand AS (
    SELECT
        s.skill_id,
        s.skills,
        COUNT(DISTINCT j.job_id) AS demand_count
    FROM job_postings_fact j
    JOIN skills_job_dim sj ON j.job_id = sj.job_id
    JOIN skills_dim s ON sj.skill_id = s.skill_id
    WHERE j.job_title_short = 'Data Analyst'
    GROUP BY s.skill_id, s.skills
),

skill_salary AS (
    SELECT
        s.skill_id,
        COUNT(j.job_id) AS salary_count,
        AVG(j.salary_year_avg) AS avg_salary,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_year_avg) AS median_salary,
        ROUND(AVG(j.salary_year_avg) - (SELECT overall_avg FROM salary_baseline), 0) AS salary_uplift
    FROM job_postings_fact j
    JOIN skills_job_dim sj ON j.job_id = sj.job_id
    JOIN skills_dim s ON sj.skill_id = s.skill_id
    WHERE j.job_title_short = 'Data Analyst'
    AND j.salary_year_avg IS NOT NULL
    GROUP BY s.skill_id
    HAVING COUNT(j.job_id) >= 30
)

SELECT
    sd.skills,
    sd.demand_count,
    ROUND(sd.demand_count * 100.0 / (SELECT total_count FROM total_jobs), 2) AS demand_percent,
    ss.salary_count,
    ROUND(ss.avg_salary,0) AS avg_salary,
    ss.median_salary,
    ss.salary_uplift
FROM skill_demand sd
JOIN skill_salary ss ON sd.skill_id = ss.skill_id
WHERE ss.salary_uplift <= 0
ORDER BY demand_percent DESC;
