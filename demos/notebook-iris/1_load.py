"""The sample data set that comes with scikit-learn."""

from sklearn.datasets import load_iris

iris = load_iris()
print(iris.data.shape)
print(iris.target_names.tolist())
