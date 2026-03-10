#11. Top skills for no degree jobs

import pandas as pd

# Load datasets
job_postings = pd.read_csv(r"path/job_postings_fact.csv")
skills_job = pd.read_csv(r"path/skills_job_dim.csv")
skills = pd.read_csv(r"path/skills_dim.csv")


df_nodegree = job_postings[
    (job_postings["job_title_short"] == "Data Analyst") &
    (job_postings["job_no_degree_mention"] == True)
].copy()

total_nodegree_jobs = df_nodegree["job_id"].nunique()

df_merge = (
    df_nodegree.merge(skills_job, on="job_id")
               .merge(skills, on="skill_id")
)

df_q11 = (
    df_merge.groupby("skills")["job_id"]
            .nunique()
            .reset_index(name="demand_count")
)

df_q11["demand_percent"] = (df_q11["demand_count"] / total_nodegree_jobs * 100).round(2)

df_q11 = df_q11.sort_values(
    "demand_count",
    ascending=False
).head(10)

print(df_q11)