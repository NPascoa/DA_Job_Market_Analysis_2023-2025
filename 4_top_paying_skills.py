import pandas as pd
import numpy as np

job_postings = pd.read_csv("path/job_postings_fact.csv")
skills_job = pd.read_csv("path/skills_job_dim.csv")
skills = pd.read_csv("path/skills_dim.csv")

# Filter Data Analyst jobs
df_da = job_postings[job_postings["job_title_short"] == "Data Analyst"]

# Total jobs
total_jobs = df_da["job_id"].nunique()

# Overall average salary
overall_avg = df_da["salary_year_avg"].mean()

# Merge tables
df_merged = (
    df_da.merge(skills_job, on="job_id")
         .merge(skills, on="skill_id")
)

# Demand per skill
skill_demand = (
    df_merged.groupby("skills")["job_id"]
    .nunique()
    .reset_index(name="demand_count")
)

skill_demand["demand_percent"] = (
    skill_demand["demand_count"] / total_jobs * 100
)

# Salary stats per skill
df_salary = df_merged[df_merged["salary_year_avg"].notna()]

skill_salary = (
    df_salary.groupby("skills")
    .agg(
        salary_count=("salary_year_avg", "count"),
        avg_salary=("salary_year_avg", "mean"),
        median_salary=("salary_year_avg", "median")
    )
    .reset_index()
)

# Filter minimum observations
skill_salary = skill_salary[skill_salary["salary_count"] >= 30]

# Merge demand + salary
df_final = skill_demand.merge(skill_salary, on="skills")

df_final["salary_uplift"] = (
    df_final["avg_salary"] - overall_avg
)

# Round
df_final = df_final.round({
    "avg_salary": 0,
    "median_salary": 0,
    "salary_uplift": 0,
    "demand_percent": 2
})

# Sort by uplift
df_salary_top15 = df_final.sort_values(
    "salary_uplift", ascending=False
).head(15)

# Sort by demand
df_demand_top15 = df_final.sort_values(
    "demand_percent", ascending=False
).head(15)

print(df_demand_top15)
