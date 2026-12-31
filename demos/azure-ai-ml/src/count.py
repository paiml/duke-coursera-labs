"""Count the holidays; the job runs this file, and so can you."""

import argparse

import pandas as pd

parser = argparse.ArgumentParser()
parser.add_argument("--data", required=True)
args = parser.parse_args()

holidays = pd.read_parquet(args.data)
print("rows:", len(holidays))
print("columns:", ", ".join(holidays.columns))
print("countries:", holidays["countryOrRegion"].nunique())
sweden = holidays[(holidays["countryRegionCode"] == "SE") & (holidays["date"].dt.year == 2030)]
print("Sweden in 2030:", len(sweden))
print(sweden[["date", "holidayName"]].head(3).to_string(index=False))
