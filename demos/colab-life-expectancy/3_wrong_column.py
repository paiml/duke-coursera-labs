"""The logic is right, the column name is a guess."""

import pandas as pd

from common import DATA

data = pd.read_csv(DATA, sep="\t")
try:
    data.groupby("continent")["life_expectancy"].mean()
except KeyError as error:
    print("KeyError:", error)
