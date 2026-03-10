--Too many mixed categories like "Full-Time and Part-Time", "Full-time and Temp work", "Full-time and Contractor"
--I will only consider the main categories (Full-time, Part-time, Contractor, Temp Work and Internship) and bundle the rest as Mixed/Other:

SELECT
    CASE
        WHEN job_schedule_type = 'Full-time' THEN 'Full-time'
        WHEN job_schedule_type = 'Contractor' THEN 'Contractor'
        WHEN job_schedule_type = 'Part-time' THEN 'Part-time'
        WHEN job_schedule_type = 'Temp work' THEN 'Temp work'
        WHEN job_schedule_type = 'Internship' THEN 'Internship'
        -- or WHEN job_postings_fact.job_schedule_type IN ('Full-time','Contractor','Part-time','Temp work','Internship') THEN job_postings_fact.job_schedule_type
        ELSE 'Mixed / Other'
    END AS schedule_group,
    COUNT(*) AS salary_count,
    ROUND(AVG(salary_year_avg), 0) AS avg_salary,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY job_postings_fact.salary_year_avg) AS median_salary
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
  AND salary_year_avg IS NOT NULL
GROUP BY schedule_group
HAVING COUNT(*) > 10
-- Excluding schedule types with fewer than 10 postings to avoid averages driven by very small samples
ORDER BY avg_salary DESC;

| Schedule Group | Job Count | Average Salary |
|----------------|-----------|----------------|
| Full-time      | 21,994    | $98,507       |
| Contractor     | 462       | $88,832       |
| Mixed / Other  | 906       | $82,632       |
| Temp work      | 39        | $82,372       |
| Internship     | 177       | $72,155       |
| Part-time      | 527       | $71,210       |

