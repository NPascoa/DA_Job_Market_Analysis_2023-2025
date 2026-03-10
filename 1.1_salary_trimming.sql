--1.1- Salary trimming - confirm results without outliers:

--Get the 99th percentile salary:
SELECT
    percentile_cont(0.99) 
    WITHIN GROUP (ORDER BY salary_year_avg) AS p99_salary
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
AND salary_year_avg IS NOT NULL;


--Get the median excluding outliers:
SELECT
    PERCENTILE_CONT(0.5) 
    WITHIN GROUP (ORDER BY salary_year_avg) AS median_trimmed
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
AND salary_year_avg IS NOT NULL
AND salary_year_avg <= (
    SELECT percentile_cont(0.99)
    WITHIN GROUP (ORDER BY salary_year_avg)
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
    AND salary_year_avg IS NOT NULL
);