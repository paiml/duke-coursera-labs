"""Serve the saved model: two measurements go in, the name of the flower comes out."""
import joblib
from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI()
model, names = joblib.load("model.joblib")


class Flower(BaseModel):
    petal_length: float
    petal_width: float


@app.post("/predict")
def predict(flower: Flower):
    found = model.predict([[flower.petal_length, flower.petal_width]])[0]
    return {"flower": str(names[found])}
