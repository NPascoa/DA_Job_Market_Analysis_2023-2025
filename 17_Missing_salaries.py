##17. Missing salaries


import pandas as pd

# Load datasets
job_postings = pd.read_csv(r"path/job_postings_fact.csv")


df = job_postings[job_postings["job_title_short"]=="Data Analyst"].copy()

total_jobs = df["job_id"].nunique()

jobs_with_salary = df["salary_year_avg"].notna().sum()

jobs_without_salary = df["salary_year_avg"].isna().sum()

percent_with_salary = round(jobs_with_salary / total_jobs * 100, 2)

percent_without_salary = round(jobs_without_salary / total_jobs * 100, 2)

summary = pd.DataFrame({
    "total_jobs": [total_jobs],
    "jobs_with_salary": [jobs_with_salary],
    "jobs_without_salary": [jobs_without_salary],
    "percent_with_salary": [percent_with_salary],
    "percent_without_salary": [percent_without_salary]
})

print(summary)
