"""The logic is right, the column name is a guess."""

import pandas as pd

# Gapminder, as packaged in jennybc/gapminder (CC0), at one commit. Each cell stands alone: paste it and run it.
REPO = "https://raw.githubusercontent.com/jennybc/gapminder"
DATA = f"{REPO}/391b5a40d3574c3b89d889dd7d72f7f3fdb4a70c/inst/extdata/gapminder.tsv"

data = pd.read_csv(DATA, sep="\t")
try:
    data.groupby("continent")["life_expectancy"].mean()
except KeyError as error:
    print("KeyError:", error)
