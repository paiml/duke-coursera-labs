"""An address that looks right. No such file exists."""

from urllib.error import HTTPError

import pandas as pd

REPO = "https://raw.githubusercontent.com/jennybc/gapminder"

try:
    pd.read_csv(f"{REPO}/main/inst/extdata/life_expectancy.csv")
except HTTPError as error:
    print(error)
