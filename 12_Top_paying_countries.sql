--12. Top paying countries

SELECT
    job_country,
    COUNT(*) AS job_count,
    ROUND(AVG(salary_year_avg), 0) AS avg_salary,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY salary_year_avg)::int as median_salary,
    ROUND(MIN(salary_year_avg),0) as min_salary,
    ROUND(MAX(salary_year_avg),0) as max_salary
FROM job_postings_fact
WHERE job_title_short='Data Analyst'
AND salary_year_avg IS NOT NULL
AND job_country IS NOT NULL
AND job_country NOT IN ('Anywhere','Remote')
GROUP BY job_country
HAVING COUNT(*) >= 30
ORDER BY avg_salary DESC
LIMIT 10;

