"""A picture classifier behind FastAPI: send a photo to /predict and get the three best labels."""
import io

import torch
from fastapi import FastAPI, File, UploadFile
from PIL import Image
from torchvision.models import MobileNet_V3_Large_Weights, mobilenet_v3_large

WEIGHTS = MobileNet_V3_Large_Weights.IMAGENET1K_V2
MODEL = mobilenet_v3_large(weights=WEIGHTS).eval()
PREPARE = WEIGHTS.transforms()
app = FastAPI()


@app.get("/")
def hello():
    """A first answer that needs no model: it shows that the service is up."""
    return {"message": "hello"}


@app.post("/predict")
def predict(file: UploadFile = File(...)):
    """Read the uploaded picture and return the three most likely labels."""
    picture = Image.open(io.BytesIO(file.file.read())).convert("RGB")
    with torch.no_grad():
        scores = MODEL(PREPARE(picture).unsqueeze(0))[0].softmax(0)
    best = scores.topk(3)
    return [
        {"label": WEIGHTS.meta["categories"][index], "percent": round(100 * score)}
        for score, index in zip(best.values.tolist(), best.indices.tolist())
    ]
