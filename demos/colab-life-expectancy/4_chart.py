"""Median life expectancy of the countries of each continent, in the first and the last year."""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd

from common import DATA

data = pd.read_csv(DATA, sep="\t")
years = data[data["year"].isin([1952, 2007])]
table = years.pivot_table(index="continent", columns="year", values="lifeExp", aggfunc="median")
print(table.round(1).to_string())
table.plot.bar(ylabel="median life expectancy, years")
plt.tight_layout()
plt.savefig("chart.png")
print("chart.png written")
