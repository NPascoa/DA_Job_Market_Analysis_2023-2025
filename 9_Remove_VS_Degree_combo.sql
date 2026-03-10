--9. Salary comparison between both remote status and degree requirement.


SELECT
    CASE
        WHEN job_work_from_home = TRUE THEN 'Remote'
        ELSE 'On-site'
    END AS work_type,
    CASE
        WHEN job_no_degree_mention = TRUE THEN 'No degree mentioned'
        ELSE 'Degree mentioned'
    END AS degree_requirement,
    COUNT(salary_year_avg) AS salary_count,
    ROUND(AVG(salary_year_avg), 0) AS avg_salary,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_year_avg)::int AS median_salary
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
AND salary_year_avg IS NOT NULL
GROUP BY
    work_type,
    degree_requirement
ORDER BY avg_salary DESC;
