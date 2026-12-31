"""The data and the model that both scripts use."""

from sklearn.datasets import load_wine
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler


def split():
    """The same split on every run."""
    return train_test_split(*load_wine(return_X_y=True), test_size=0.25, random_state=7)


def model(strength):
    """Scaled logistic regression; a small value of C holds the weights back hard."""
    return make_pipeline(StandardScaler(), LogisticRegression(C=strength))
