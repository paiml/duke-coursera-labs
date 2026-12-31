"""The same plot with the names the data really has, and the number behind it."""

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd
from sklearn.datasets import load_iris

iris = load_iris()
data = pd.DataFrame(iris.data, columns=iris.feature_names)
data["species"] = iris.target_names[iris.target]
plt.scatter(data["petal length (cm)"], data["petal width (cm)"], c=iris.target)
plt.xlabel("petal length (cm)")
plt.ylabel("petal width (cm)")
plt.savefig("iris.png")
print(data.groupby("species")["petal length (cm)"].mean().round(2).to_string())
print("iris.png written")
