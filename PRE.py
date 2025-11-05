import pandas as pd

# Load the dataset
df = pd.read_csv('NCRB_Table_1A.1.csv')

# Melt the dataframe to long format
df_melted = df.melt(id_vars=["State/UT", "Year"], 
                    var_name="Crime_Type", 
                    value_name="Cases_Reported")

# Rename columns to match SQL schema
df_melted.columns = ["state", "year", "crime_type", "cases_reported"]

# Export to CSV for SQL import
df_melted.to_csv("ipc_crime_sql_ready.csv", index=False)
