import pandas as pd
import numpy as np

job_postings_fact = pd.read_csv("path/job_postings_fact.csv")
skills_job_dim = pd.read_csv("path/skills_job_dim.csv")
skills_dim = pd.read_csv("path/skills_dim.csv")

#FilterDA jobs
da_jobs = job_postings_fact[
    job_postings_fact["job_title_short"] == "Data Analyst"
][["job_id", "salary_year_avg"]]

total_da_jobs = len(da_jobs)
overall_avg_salary = da_jobs["salary_year_avg"].dropna().mean()


#Skill demand (all DA jobs, salary not required)
merged_demand = (
    skills_job_dim
    .merge(skills_dim, on="skill_id")
    .merge(da_jobs, on="job_id", how="inner")
)

skill_demand = (
    merged_demand.groupby(["skill_id", "skills"])
    .agg(demand_count=("job_id", "nunique"))
    .reset_index()
)

skill_demand["demand_percent"] = (
    skill_demand["demand_count"] / total_da_jobs * 100
).round(2)

# Skill salary metrics (only DA jobs with salary)
merged_salary = merged_demand[merged_demand["salary_year_avg"].notna()]

skill_salary = (
    merged_salary.groupby(["skill_id", "skills"])
    .agg(
        salary_count=("salary_year_avg", "count"),
        avg_salary=("salary_year_avg", "mean"),
        median_salary=("salary_year_avg", "median")
    )
    .reset_index()
)

# minimum sample size (>= 30)
skill_salary = skill_salary[skill_salary["salary_count"] >= 30]


#Combine demand + salary + salary uplift
skill_metrics = (
    skill_demand.merge(skill_salary, on=["skill_id", "skills"], how="inner")
)

skill_metrics["salary_uplift"] = (
    skill_metrics["avg_salary"] - overall_avg_salary
)


#Compute medians for quadrant thresholds
demand_median = skill_metrics["demand_percent"].median()
uplift_median = skill_metrics["salary_uplift"].median()

# Assign quadrants
def classify_quadrant(row):
    if row["demand_percent"] >= demand_median and row["salary_uplift"] >= uplift_median:
        return "Q1 - Optimal (High demand, High uplift)"
    elif row["demand_percent"] < demand_median and row["salary_uplift"] >= uplift_median:
        return "Q2 - Niche premium (Low demand, High uplift)"
    elif row["demand_percent"] < demand_median and row["salary_uplift"] < uplift_median:
        return "Q3 - Low value (Low demand, Low uplift)"
    else:
        return "Q4 - Baseline (High demand, Low uplift)"

skill_metrics["quadrant"] = skill_metrics.apply(classify_quadrant, axis=1)

# Final output: Q1 skills sorted by demand% and salary uplift
q1_optimal = (
    skill_metrics[skill_metrics["quadrant"] == "Q1 - Optimal (High demand, High uplift)"]
    .sort_values(["demand_percent", "salary_uplift"], ascending=False)
    .head(25)
)

q1_optimal
