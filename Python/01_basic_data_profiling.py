import os
import sys

import pandas as pd

# Pass the folder that holds the raw CSVs as the first argument. With no argument
# the script looks for Raw_Data/ next to the repository root, which is where the
# .gitignore expects the source files to sit.
default_folder = os.path.join(os.path.dirname(os.path.abspath(__file__)), os.pardir, "Raw_Data")
raw_folder = sys.argv[1] if len(sys.argv) > 1 else default_folder

if not os.path.isdir(raw_folder):
    sys.exit(
        f"Raw data folder not found: {raw_folder}\n"
        "Usage: python Python/01_basic_data_profiling.py <folder-with-csv-files>"
    )

# Get all CSV files
csv_files = sorted(file for file in os.listdir(raw_folder) if file.endswith(".csv"))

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
