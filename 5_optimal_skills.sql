**What are the most optimal skills to learn (aka it’s in high demand and a high-paying skill) for a data analyst?** 

/*Q5 — Optimal skills (High Demand + High Pay) for Data Analysts

Logic:
- Filter everything to job_title_short = 'Data Analyst'
- Demand % uses ALL DA postings (salary not required)
- Salary metrics use ONLY DA postings where salary_year_avg IS NOT NULL
- Salary uplift = skill_avg_salary - overall_avg_salary
- Apply a minimum salary observation threshold per skill (default: 30)
- Define quadrant thresholds using medians (defensible, non-arbitrary)
*/

WITH da_jobs AS (
    SELECT
        job_postings_fact.job_id,
        job_postings_fact.salary_year_avg
    FROM job_postings_fact
    WHERE job_postings_fact.job_title_short = 'Data Analyst'
),

da_job_counts AS (
    SELECT 
        COUNT(*)::numeric AS total_da_jobs
    FROM da_jobs
),

overall_salary AS (
    SELECT 
        AVG(da_jobs.salary_year_avg)::numeric AS overall_avg_salary
    FROM da_jobs
    WHERE da_jobs.salary_year_avg IS NOT NULL
),

skill_demand AS (
    SELECT
        skills_dim.skill_id,
        skills_dim.skills,
        COUNT(DISTINCT skills_job_dim.job_id)::numeric AS demand_count,
        ROUND((COUNT(DISTINCT skills_job_dim.job_id)::numeric / da_job_counts.total_da_jobs) * 100, 2) AS demand_percent
    FROM skills_job_dim
    JOIN skills_dim
        ON skills_job_dim.skill_id = skills_dim.skill_id
    JOIN da_jobs
        ON skills_job_dim.job_id = da_jobs.job_id
    CROSS JOIN da_job_counts
    --we just need to join the total which is the same for every row
    GROUP BY
        skills_dim.skill_id,
        skills_dim.skills,
        da_job_counts.total_da_jobs
),

skill_salary AS (
    SELECT
        skills_dim.skill_id,
        skills_dim.skills,
        COUNT(da_jobs.salary_year_avg)::int AS salary_count,
        AVG(da_jobs.salary_year_avg)::numeric AS avg_salary,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY da_jobs.salary_year_avg)::numeric AS median_salary
    FROM skills_job_dim
    JOIN skills_dim
        ON skills_job_dim.skill_id = skills_dim.skill_id
    JOIN da_jobs
        ON skills_job_dim.job_id = da_jobs.job_id
    WHERE da_jobs.salary_year_avg IS NOT NULL
    GROUP BY
        skills_dim.skill_id,
        skills_dim.skills
    HAVING COUNT(da_jobs.salary_year_avg) >= 30
),

skill_metrics AS (
    SELECT
        skill_demand.skill_id,
        skill_demand.skills,
        skill_demand.demand_count,
        skill_demand.demand_percent,
        skill_salary.salary_count,
        skill_salary.avg_salary,
        skill_salary.median_salary,
        (skill_salary.avg_salary - overall_salary.overall_avg_salary) AS salary_uplift
    FROM skill_demand
    JOIN skill_salary
        ON skill_demand.skill_id = skill_salary.skill_id
    CROSS JOIN overall_salary
    WHERE skill_salary.salary_count >= 30
),

thresholds AS (
    SELECT
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY skill_metrics.demand_percent) AS demand_median,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY skill_metrics.salary_uplift) AS uplift_median
        -- the medians because it splits the data into two halves. half above and half below the median.
    FROM skill_metrics
),

quadrants AS (
    SELECT
        skill_metrics.skill_id,
        skill_metrics.skills,
        skill_metrics.demand_count,
        skill_metrics.demand_percent,
        skill_metrics.salary_count,
        skill_metrics.avg_salary,
        skill_metrics.median_salary,
        skill_metrics.salary_uplift,
        thresholds.demand_median,
        thresholds.uplift_median,
        -- in here I really just needed the skills column and the case. included all for "debugging".
        CASE
            WHEN skill_metrics.demand_percent >= thresholds.demand_median
                 AND skill_metrics.salary_uplift >= thresholds.uplift_median
                THEN 'Q1 - Optimal (High demand, High uplift)'
            WHEN skill_metrics.demand_percent < thresholds.demand_median
                 AND skill_metrics.salary_uplift >= thresholds.uplift_median
                THEN 'Q2 - Niche premium (Low demand, High uplift)'
            WHEN skill_metrics.demand_percent < thresholds.demand_median
                 AND skill_metrics.salary_uplift < thresholds.uplift_median
                THEN 'Q3 - Low value (Low demand, Low uplift)'
            ELSE
                'Q4 - Baseline (High demand, Low uplift)'
        END AS quadrant
    FROM skill_metrics
    CROSS JOIN thresholds
)

SELECT
    quadrants.skills,
    quadrants.demand_percent,
    quadrants.salary_uplift,
    quadrants.salary_count,
    quadrants.avg_salary,
    quadrants.median_salary,
    quadrants.quadrant
FROM quadrants
WHERE quadrants.quadrant = 'Q1 - Optimal (High demand, High uplift)'
ORDER BY
    quadrants.demand_percent DESC,
    quadrants.salary_uplift DESC
    





