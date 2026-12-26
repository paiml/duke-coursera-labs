"""Train a wine rating model, log it, and register it as the champion.

Start the server first: make server
"""

import os
from pathlib import Path

import mlflow
import pandas as pd
from sklearn.linear_model import Ridge
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import OneHotEncoder

DATA = Path(__file__).resolve().parent.parent / "wine-ratings.csv"
FEATURES = ["region", "variety"]
NAME = "wine-rating"
ALIAS = "champion"


def train(data=DATA):
    """Fit a small model that predicts the rating from region and variety."""
    frame = pd.read_csv(data).dropna(subset=[*FEATURES, "rating"])
    model = make_pipeline(OneHotEncoder(handle_unknown="ignore"), Ridge())
    return model.fit(frame[FEATURES], frame["rating"]), frame


def register(uri):
    """Log and register the model. Return the version that is now the champion."""
    mlflow.set_tracking_uri(uri)
    model, frame = train()
    sample = frame[FEATURES].head(2)
    with mlflow.start_run(run_name="wine-rating"):
        mlflow.log_metric("r2", model.score(frame[FEATURES], frame["rating"]))
        info = mlflow.sklearn.log_model(
            model, "model", registered_model_name=NAME, input_example=sample
        )
    version = info.registered_model_version
    mlflow.MlflowClient().set_registered_model_alias(NAME, ALIAS, version)
    return version


if __name__ == "__main__":
    print("version", register(os.environ.get("MLFLOW_TRACKING_URI", "http://127.0.0.1:5000")))
