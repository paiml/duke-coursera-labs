"""Train the housing model and save it next to this file.

A saved scikit-learn model only loads with the version that wrote it. So the
lab keeps the data and trains again: it takes less than one second.
"""

from pathlib import Path

import joblib
import pandas as pd
from sklearn.ensemble import GradientBoostingRegressor

HERE = Path(__file__).resolve().parent
DATA = HERE / "housing.csv"
MODEL = HERE / "boston_housing_prediction.joblib"
FEATURES = ["CHAS", "RM", "TAX", "PTRATIO", "LSTAT"]
TARGET = "MEDV"


def train(data=DATA, model=MODEL):
    """Fit the model, save it, and return it."""
    frame = pd.read_csv(data)
    fitted = GradientBoostingRegressor(random_state=0).fit(frame[FEATURES], frame[TARGET])
    joblib.dump(fitted, model)
    return fitted


if __name__ == "__main__":
    train()
    print(f"Saved {MODEL.name}")
