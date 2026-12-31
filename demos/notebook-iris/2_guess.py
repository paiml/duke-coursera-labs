"""Column names as one would guess them."""

import pandas as pd
from sklearn.datasets import load_iris

iris = load_iris()
data = pd.DataFrame(iris.data, columns=iris.feature_names)
try:
    data["petal_length"]
except KeyError as error:
    print("KeyError:", error)
