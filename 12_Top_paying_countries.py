#12. Top paying countries:

import pandas as pd

# Load datasets
job_postings = pd.read_csv(r"path/job_postings_fact.csv")
skills_job = pd.read_csv(r"path/skills_job_dim.csv")
skills = pd.read_csv(r"path/skills_dim.csv")


df=job_postings[
    (job_postings["job_title_short"]=="Data Analyst") &
    (job_postings["salary_year_avg"].notna()) &            
    (job_postings["job_country"].notna()) &
    (~job_postings["job_country"].isin(["Anywhere", "Remote"]))
].copy()

df_q12 = (
    df.groupby("job_country")["salary_year_avg"]
    .agg(
        job_count="count",
        avg_salary="mean",
        median_salary="median",
        minimum_salary="min",
        maximum_salary="max"
    )
    .reset_index()
)

df_q12 = df_q12[df_q12["job_count"] >= 30]

df_q12["avg_salary"] = df_q12["avg_salary"].round().astype(int)
df_q12["median_salary"] = df_q12["median_salary"].round().astype(int)

df_q12 = df_q12.sort_values("avg_salary", ascending=False).head(10)

print(df_q12)