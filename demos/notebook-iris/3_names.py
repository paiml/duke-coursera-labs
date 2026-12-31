"""Ask the data for its names."""

from sklearn.datasets import load_iris

for name in load_iris().feature_names:
    print(name)
