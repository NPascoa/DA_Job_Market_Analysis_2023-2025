#1- What are the skills required for the top-paying data analyst jobs?

import pandas as pd

job_postings_fact=pd.read_csv("csv file location")
company_dim=pd.read_csv("csv file location")
skills_dim=pd.read_csv("csv file location")
skills_job_dim=pd.read_csv("csv file location")

# Step 1: Filter the top-paying jobs (90th percentile and above)
percentile_90 = job_postings_fact[
    (job_postings_fact['job_title_short'] == 'Data Analyst') &
    (job_postings_fact['salary_year_avg'].notna())
]['salary_year_avg'].quantile(0.9)

top_paying_jobs = job_postings_fact[
    (job_postings_fact['job_title_short'] == 'Data Analyst') &
    (job_postings_fact['salary_year_avg'] >= percentile_90) &
    (job_postings_fact['salary_year_avg'].notna())
][['job_id']]

# Step 2: Count the total number of top-paying jobs
total_top_jobs = top_paying_jobs.shape[0]

# Step 3: Join with skills_job_dim and skills_dim to get skills for top-paying jobs
top_paying_jobs = top_paying_jobs.merge(skills_job_dim, on='job_id', how='inner')
top_paying_jobs = top_paying_jobs.merge(skills_dim, on='skill_id', how='inner')

# Step 4: Calculate job count per skill
skill_counts = top_paying_jobs.groupby('skills').agg(job_count=('job_id', 'nunique')).reset_index()

# Step 5: Calculate the percentage of top-paying jobs for each skill
skill_counts['pct_of_top_paying_jobs'] = (skill_counts['job_count'] / total_top_jobs) * 100

# Step 6: Filter skills with more than 10 jobs
skill_counts = skill_counts[skill_counts['job_count'] > 10]

# Step 7: Sort by percentage of top-paying jobs
skill_counts = skill_counts.sort_values(by='pct_of_top_paying_jobs', ascending=False)

# Step 8: Round the percentage to 2 decimal places
skill_counts['pct_of_top_paying_jobs'] = skill_counts['pct_of_top_paying_jobs'].round(2)

# Display the final result
print(skill_counts[['skills', 'job_count', 'pct_of_top_paying_jobs']])