##10. Top skills for remote jobs

import pandas as pd

# Load datasets
job_postings = pd.read_csv(r"path/job_postings_fact.csv")
skills_job = pd.read_csv(r"path/skills_job_dim.csv")
skills = pd.read_csv(r"path/skills_dim.csv")

# Filter remote DA jobs
df_remote = job_postings[
    (job_postings["job_title_short"] == "Data Analyst") &
    (job_postings["job_work_from_home"] == True)
].copy()

# Total number of remote jobs
total_remote_jobs = df_remote["job_id"].nunique()

# Merge tables
df_merge = (
    df_remote.merge(skills_job, on="job_id")
             .merge(skills, on="skill_id")
)

# Calculate demand count
df_q10 = (
    df_merge.groupby("skills")["job_id"]
    .nunique()
    .reset_index(name="demand_count")
)

# Calculate demand percent
df_q10["demand_percent"] = (
    df_q10["demand_count"] / total_remote_jobs * 100
)

# Round percent
df_q10["demand_percent"] = df_q10["demand_percent"].round(2)

# Sort and get top 10
df_q10 = df_q10.sort_values(
    "demand_count",
    ascending=False
).head(10)




