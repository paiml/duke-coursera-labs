"""The file that is there. Look at its shape and names before writing more code."""

import pandas as pd

from common import DATA

data = pd.read_csv(DATA, sep="\t")
print(data.shape)
print(list(data.columns))
