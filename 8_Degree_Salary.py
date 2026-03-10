#8. How do degree vs non-degree roles compare in pay?

import pandas as pd

job_postings_fact = pd.read_csv("path/job_postings_fact.csv")

# Filtering data:
df = job_postings_fact[
    (job_postings_fact["job_title_short"] == "Data Analyst") &
    (job_postings_fact["salary_year_avg"].notna())
].copy()

# Lets convert True and False from job_no_degree_mention column to actual names:
df["degree_requirement"] = df["job_no_degree_mention"].map({
    True: "No degree mentioned",
    False: "Degree mentioned"
})

# Group and get metrics:
df_q8 = (
    df.groupby("degree_requirement")["salary_year_avg"]
      .agg(
          salary_count="count",
          avg_salary="mean",
          median_salary="median"
      )
      .reset_index()
)

# Round for presentation
df_q8["avg_salary"] = df_q8["avg_salary"].round(0).astype(int)
df_q8["median_salary"] = df_q8["median_salary"].round(0).astype(int)

# Sort
df_q8 = df_q8.sort_values("avg_salary", ascending=False)

