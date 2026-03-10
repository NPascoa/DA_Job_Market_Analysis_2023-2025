##16. SKill pair analysis

import pandas as pd

# Load datasets
job_postings = pd.read_csv(r"path/job_postings_fact.csv")
skills_job = pd.read_csv(r"path/skills_job_dim.csv")
skills = pd.read_csv(r"path/skills_dim.csv")


print("filtering DA jobs")
#Only DA jobs and we just need the job_id to merge later:
df = job_postings.loc[job_postings["job_title_short"] == "Data Analyst",["job_id"]]

#Total DA job postings:
total_da_jobs=len(df)

print("get DA jobs skills only")
#Keep only relevant skills for DA jobs:
df_skills = skills_job.merge(df, on="job_id")

print("get skill pairs")
#Generate pairs:
pairs = df_skills.merge(
    df_skills,
    on="job_id",
)#this gave skill_id_x and skill_id_y columns

#We dont want repeated pairs:
pairs = pairs[
    pairs["skill_id_x"] < pairs["skill_id_y"]
]

#Count frequencies
pair_counts = (
    pairs.groupby(["skill_id_x", "skill_id_y"])
         .size()
         .reset_index(name="pair_count")
         .sort_values("pair_count", ascending=False)
)

#Get the skill names for each column:
pair_counts = pair_counts.merge(
    skills,
    left_on="skill_id_x",
    right_on="skill_id"
).rename(columns={"skills": "skill_1"}).drop(columns="skill_id")

pair_counts = pair_counts.merge(
    skills,
    left_on="skill_id_y",
    right_on="skill_id"
).rename(columns={"skills": "skill_2"}).drop(columns="skill_id")

pair_counts["percentage"] = (pair_counts["pair_count"] / total_da_jobs * 100).round(1)

pair_counts = pair_counts[["skill_1", "skill_2", "pair_count","percentage"]]

pair_counts.head(20)





