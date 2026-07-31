import pandas as pd
import os

# Raw data folder path
raw_folder = r"C:\Users\hp\Desktop\Olist_Ecommerce_Project\Raw_Data"

# Get all CSV files
csv_files = [file for file in os.listdir(raw_folder) if file.endswith(".csv")]

print("Total CSV files found:", len(csv_files))
print("-" * 50)

# Check each CSV file
for file in csv_files:
    file_path = os.path.join(raw_folder, file)

    print("File Name:", file)

    df = pd.read_csv(file_path)

    print("Rows:", df.shape[0])
    print("Columns:", df.shape[1])
    print("Duplicate Rows:", df.duplicated().sum())
    print("Missing Values:", df.isnull().sum().sum())
    print("Column Names:")
    print(df.columns.tolist())

    print("-" * 50)