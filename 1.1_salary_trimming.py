#1.1- Trimming outliers

import pandas as pd

job_postings_fact=pd.read_csv("...csv")

df = job_postings_fact[
    (job_postings_fact["job_title_short"] == "Data Analyst") &
    (job_postings_fact["salary_year_avg"].notna())
].copy()

p99_salary = df["salary_year_avg"].quantile(0.99)


df_trimmed = df[df["salary_year_avg"] <= p99_salary]

median_trimmed = df_trimmed["salary_year_avg"].median()

print(median_trimmed)