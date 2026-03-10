import pandas as pd

df_job_postings_fac=pd.read_csv(r"path\job_postings_fact.csv")

df_q7=df_job_postings_fac[(df_job_postings_fac["job_title_short"]=="Data Analyst")&(df_job_postings_fac["salary_year_avg"].notna())].copy()

df_q7["work_type"]=df_q7["job_work_from_home"].map({True:"Remote", False:"On-Site"})

df_q7_final=df_q7.groupby("work_type").agg(
    salary_count=("salary_year_avg","count"),
    avg_salary=("salary_year_avg","mean"),
    median_salary=("salary_year_avg","median") 
).reset_index()

df_q7_final
