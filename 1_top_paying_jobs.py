#1- What are the top-paying data analyst jobs?**

import pandas as pd

job_postings_fact=pd.read_csv("csv file location")
company_dim=pd.read_csv("csv file location")
skills_dim=pd.read_csv("csv file location")
skills_job_dim=pd.read_csv("csv file location")

#Filter DAs and non-null salaries
filtered = job_postings_fact[
    (job_postings_fact['job_title_short'] == 'Data Analyst') &
    (job_postings_fact['salary_year_avg'].notna())
]

#Median salary
median_salary = filtered['salary_year_avg'].median()

#Merge with company_dim 
merged = filtered.merge(
    company_dim[['company_id', 'name']],
    on='company_id',
    how='left'
)

#Add median salary column (could've used a corss join)
merged['median_salary'] = median_salary

#Sort and select top 10
result = (
    merged
    .sort_values(by='salary_year_avg', ascending=False)
    .head(10)
    [['job_id',
      'job_title',
      'job_location',
      'job_schedule_type',
      'salary_year_avg',
      'median_salary',
      'job_posted_date',
      'job_work_from_home',
      'name']]
)

# Optional: rename columns to match SQL output
result = result.rename(columns={
    'job_work_from_home': 'remote_work',
    'name': 'company_name'
})

print(result)
