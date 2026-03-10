--17. Missing salaries

WITH filtered_jobs AS (
    SELECT
        job_id,
        salary_year_avg
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
),

salary_counts AS (
    SELECT
        COUNT(*) AS total_jobs,
        COUNT(salary_year_avg) AS jobs_with_salary,
        COUNT(*) - COUNT(salary_year_avg) AS jobs_without_salary
    FROM filtered_jobs
)

SELECT
    total_jobs,
    jobs_with_salary,
    jobs_without_salary,
    ROUND(100.0 * jobs_with_salary / total_jobs, 2) AS percent_with_salary,
    ROUND(100.0 * jobs_without_salary / total_jobs, 2) AS percent_without_salary
FROM salary_counts;

