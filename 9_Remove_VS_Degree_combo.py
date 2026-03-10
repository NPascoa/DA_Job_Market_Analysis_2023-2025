#9. Salary comparison between both remote status and degree requirement.

import pandas as pd

job_postings_fact = pd.read_csv("path/job_postings_fact.csv")

df = job_postings_fact[
    (job_postings_fact["job_title_short"] == "Data Analyst") &
    (job_postings_fact["salary_year_avg"].notna())
].copy()

df["work_type"] = df["job_work_from_home"].map({
    True: "Remote",
    False: "On-site"
})

df["degree_requirement"] = df["job_no_degree_mention"].map({
    True: "No degree mentioned",
    False: "Degree mentioned"
})

df_q9 = (
    df.groupby(["work_type", "degree_requirement"])["salary_year_avg"]
      .agg(
          salary_count="count",
          avg_salary="mean",
          median_salary="median"
      )
      .reset_index()
)

df_q9["avg_salary"] = df_q9["avg_salary"].round(0).astype(int)
df_q9["median_salary"] = df_q9["median_salary"].round(0).astype(int)

df_q9 = df_q9.sort_values("avg_salary", ascending=False)


