--13. Countries with most job postings

SELECT
    job_country,
    job_count,
    ROUND(job_count * 100.0 / SUM(job_count) OVER (), 2) AS job_percent
FROM (
    SELECT
        job_country,
        COUNT(*) AS job_count
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
      AND job_country IS NOT NULL
      AND job_country NOT IN ('Anywhere', 'Remote')
    GROUP BY job_country
) AS country_counts
ORDER BY job_count DESC
LIMIT 10;