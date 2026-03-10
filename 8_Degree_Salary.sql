--8. How do degree vs non-degree roles compare in pay?


SELECT
    CASE 
        WHEN job_no_degree_mention=TRUE THEN 'No degree mentioned'
        ELSE 'Degree mentioned'
    END as degree_requirement,
    COUNT(*) AS salary_count,
    ROUND(AVG(salary_year_avg), 0) AS avg_salary,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY job_postings_fact.salary_year_avg) AS median_salary
FROM job_postings_fact
WHERE job_title_short='Data Analyst'
AND salary_year_avg IS NOT NULL
GROUP BY job_no_degree_mention;
