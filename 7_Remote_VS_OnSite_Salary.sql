--How does salary differ between remote vs on-site roles? 

SELECT
    CASE 
        WHEN job_work_from_home=TRUE THEN 'Remote'
        ELSE 'On-site'
    END AS work_type,
    COUNT(*) AS salary_count,
    ROUND(AVG(salary_year_avg), 0) AS avg_salary,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY job_postings_fact.salary_year_avg) AS median_salary
FROM job_postings_fact
WHERE job_title_short='Data Analyst'
AND salary_year_avg IS NOT NULL
GROUP BY job_work_from_home;
