"""Flask microservice that loads a saved model and serves predictions."""

import logging

import joblib
import pandas as pd
from flask import Flask, jsonify, request

from train import FEATURES, MODEL

app = Flask(__name__)
app.logger.setLevel(logging.INFO)


@app.route("/")
def home():
    """Say what this service does."""
    return "<h3>Sklearn Prediction Home</h3>"


@app.route("/predict", methods=["POST"])
def predict():
    """Predict a house price, in 1000 dollars.

    The input has one column per feature, and one entry per house:

    {"CHAS": {"0": 0}, "RM": {"0": 6.575}, "TAX": {"0": 296.0},
     "PTRATIO": {"0": 15.3}, "LSTAT": {"0": 4.98}}

    The result looks like {"prediction": [27.4]}
    """
    if not MODEL.exists():
        return jsonify({"error": "No model. Run: python3 train.py"}), 503
    payload = request.get_json(silent=True) or {}
    missing = [name for name in FEATURES if name not in payload]
    if missing:
        return jsonify({"error": f"Missing: {', '.join(missing)}"}), 400
    frame = pd.DataFrame(payload)[FEATURES]
    app.logger.info("Payload: %s", frame.to_dict(orient="records"))
    # No scaler here. A scaler that is fitted on one row turns each value into 0,
    # and then every house gets the same price.
    return jsonify({"prediction": joblib.load(MODEL).predict(frame).tolist()})


if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=True)
