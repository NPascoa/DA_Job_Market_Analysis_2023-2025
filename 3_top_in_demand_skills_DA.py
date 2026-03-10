import pandas as pd

# Load datasets
job_postings = pd.read_csv("path/job_postings_fact.csv")
skills_job = pd.read_csv("path/skills_job_dim.csv")
skills = pd.read_csv("path/skills_dim.csv")

# Filter for Data Analyst roles
da_jobs = job_postings[job_postings["job_title_short"] == "Data Analyst"]

# Merge tables
merged = (
    da_jobs[["job_id"]]
    .merge(skills_job, on="job_id", how="inner")
    .merge(skills, on="skill_id", how="inner")
)

# Count skill frequency
skill_counts = (
    merged.groupby("skills")
    .size()
    .reset_index(name="demand_count")
)

# Calculate demand percentage
total_jobs = da_jobs["job_id"].nunique()

skill_counts["demand_percentage"] = (
    skill_counts["demand_count"] / total_jobs * 100
).round(2)

# Sort descending
skill_counts = skill_counts.sort_values(
    "demand_percentage", ascending=False
)

print(skill_counts.head(15))
