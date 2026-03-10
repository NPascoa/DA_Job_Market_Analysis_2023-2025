#15. Skills demand over time

import pandas as pd

# Load datasets
print("Loading data")
job_postings = pd.read_csv(r"path/job_postings_fact.csv")
skills_job = pd.read_csv(r"path/skills_job_dim.csv")
skills = pd.read_csv(r"path/skills_dim.csv")
print("Processing data")

#lets merge all tables
df=job_postings.merge(skills_job, on="job_id").merge(skills,on="skill_id")

#format to datetime and get the period:
df["job_posted_date"]=pd.to_datetime(df["job_posted_date"])
df["month"]=df["job_posted_date"].dt.to_period("M")

#filtre our df:
df_q15=df[df["job_title_short"]=="Data Analyst"].copy()


skills_list = ["sql", "python", "excel", "power bi", "tableau", "r"]

monthly_total = (
    df_q15.groupby("month")["job_id"]
    .nunique()
    .reset_index(name="total_jobs")
)

monthly_skill = (
    df_q15[df_q15["skills"].str.lower().isin(skills_list)]
    .groupby(["month", "skills"])["job_id"]
    .nunique()
    .reset_index(name="skill_jobs")
)

df_q15_final = monthly_skill.merge(
    monthly_total,
    on="month"
)

df_q15_final["skill_percent"] = (
    df_q15_final["skill_jobs"]
    / df_q15_final["total_jobs"]
    * 100
).round(2)

print(df_q15_final)
