--14. Demand DA roles over time

--MONTHLY:

WITH monthly AS (
    SELECT
        DATE_TRUNC('month', job_posted_date)::date AS month,
        --round dates to the start of the respective month
        COUNT(*) AS job_postings
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
    AND job_posted_date IS NOT NULL
    GROUP BY month
),

final AS (
    SELECT
        month,
        job_postings,
        LAG(job_postings) OVER (ORDER BY month) AS prev_month,
        --to get the job_postings value from the previous row
        ROUND(100.0 * (job_postings - LAG(job_postings) OVER (ORDER BY month))
            / NULLIF(LAG(job_postings) OVER (ORDER BY month), 0),2) AS mom_pct_change,
        ROUND(AVG(job_postings) OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),
            0
        ) AS moving_avg_3mo
    FROM monthly
)

SELECT *
FROM final
ORDER BY month;


-- Month mox posts
SELECT
    DATE_TRUNC('month', job_posted_date)::date AS month,
    COUNT(*) AS job_postings
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY month
ORDER BY job_postings DESC
LIMIT 1;

-- Month lowest posts
SELECT
    DATE_TRUNC('month', job_posted_date)::date AS month,
    COUNT(*) AS job_postings
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY month
ORDER BY job_postings ASC
LIMIT 1;

-- First month
SELECT
    DATE_TRUNC('month', job_posted_date)::date AS month,
    COUNT(*) AS job_postings
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY month
ORDER BY month ASC
LIMIT 1;

-- Last month
SELECT
    DATE_TRUNC('month', job_posted_date)::date AS month,
    COUNT(*) AS job_postings
FROM job_postings_fact
WHERE job_title_short = 'Data Analyst'
GROUP BY month
ORDER BY month DESC
LIMIT 1;





/*QUARTERLY:

WITH quarterly AS (
    SELECT
        DATE_TRUNC('quarter', job_posted_date)::date AS quarter,
        COUNT(*) AS job_postings
    FROM job_postings_fact
    WHERE job_title_short = 'Data Analyst'
      AND job_posted_date IS NOT NULL
    GROUP BY quarter
),

final AS (
    SELECT
        quarter,
        job_postings,
        LAG(job_postings) OVER (
            ORDER BY quarter
        ) AS prev_quarter_postings,
        ROUND(
            100.0 *
            (job_postings - LAG(job_postings) OVER (ORDER BY quarter))
            /
            NULLIF(LAG(job_postings) OVER (ORDER BY quarter), 0),
            2
        ) AS qoq_pct_change,
        ROUND(
            AVG(job_postings) OVER (
                ORDER BY quarter
                ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
            ),
            0
        ) AS postings_4q_ma
    FROM quarterly

)

SELECT *
FROM final
ORDER BY quarter;
*/