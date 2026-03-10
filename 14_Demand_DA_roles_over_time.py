#14. Demand DA roles over time

import pandas as pd

# Load datasets
job_postings = pd.read_csv(r"path/job_postings_fact.csv")


df=job_postings[
    (job_postings["job_title_short"]=="Data Analyst")&
    (job_postings["job_posted_date"].notna())
].copy()

#convert job posted date to datetime type:
df["job_posted_date"]=pd.to_datetime(df["job_posted_date"])
#get just the year-month combo:
df["month"]=df["job_posted_date"].dt.to_period("M")

df_q14=df.groupby("month").size().reset_index(name="job_postings").sort_values("month")

df_q14["prev_month_postings"] = df_q14["job_postings"].shift(1)

df_q14["mom_pct_change"] = (
    (df_q14["job_postings"] - df_q14["prev_month_postings"])
    / df_q14["prev_month_postings"]
    * 100
).round(2)

df_q14["postings_3mo_ma"] = (
    df_q14["job_postings"]
    .rolling(3)
    .mean()
    .round(2)
)

df_q14




#Quarterly:

# da["quarter"] = da["job_posted_date"].dt.to_period("Q").dt.to_timestamp()

# quarterly = (
#     da.groupby("quarter")
#       .size()
#       .reset_index(name="job_postings")
#       .sort_values("quarter")
# )

# quarterly["prev_quarter_postings"] = quarterly["job_postings"].shift(1)

# quarterly["qoq_pct_change"] = (
#     (quarterly["job_postings"] - quarterly["prev_quarter_postings"])
#     / quarterly["prev_quarter_postings"]
#     (* 100)
# ).round(2)

# quarterly["postings_4q_ma"] = (
#     quarterly["job_postings"]
#     .rolling(4)
#     .mean()
#     .round(0)
# )