import pandas as pd

job_postings_fact = pd.read_csv("path/job_postings_fact.csv")

df = job_postings_fact[
    (job_postings_fact["job_title_short"] == "Data Analyst") &
    (job_postings_fact["salary_year_avg"].notna()) &
    (job_postings_fact["job_schedule_type"].notna())
].copy()

df_q6 = (
    df.groupby("job_schedule_type")["salary_year_avg"]
      .agg(
          salary_count="count",
          avg_salary="mean",
          median_salary="median"
      )
      .reset_index()
)

df_q6 = df_q6.sort_values("avg_salary", ascending=False)

