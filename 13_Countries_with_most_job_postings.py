#12. Top paying countries:

import pandas as pd

# Load datasets
job_postings = pd.read_csv(r"path/job_postings_fact.csv")
skills_job = pd.read_csv(r"path/skills_job_dim.csv")
skills = pd.read_csv(r"path/skills_dim.csv")

df=job_postings[
    (job_postings["job_title_short"]=="Data Analyst")&
    (job_postings["job_country"].notna())&
    (~job_postings["job_country"].isin(["Anywhere","Remote"]))
].copy()

df_q13=df.groupby("job_country")["job_id"].count().reset_index(name="job_count").sort_values("job_count",ascending=False)

total_job_count=df_q13.sum("job_count")
print(total_job_count)
