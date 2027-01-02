"""Say what is in a picture with a small model, on the processor of this machine."""
import sys
import time

import numpy as np
import onnxruntime as ort
from PIL import Image

MEAN = np.array([0.485, 0.456, 0.406], dtype=np.float32)
STD = np.array([0.229, 0.224, 0.225], dtype=np.float32)


def prepare(path):
    """Scale the short side to 256, cut the 224 pixel square out of the middle, normalize."""
    picture = Image.open(path).convert("RGB")
    short = min(picture.size)
    picture = picture.resize((round(picture.width * 256 / short), round(picture.height * 256 / short)))
    left, top = (picture.width - 224) // 2, (picture.height - 224) // 2
    pixels = np.asarray(picture.crop((left, top, left + 224, top + 224)), dtype=np.float32) / 255
    return ((pixels - MEAN) / STD).transpose(2, 0, 1)[None]


def main(model, path):
    """Print the three most likely labels and the time of one prediction."""
    with open("/models/synset.txt", encoding="utf-8") as lines:
        labels = [line.split(" ", 1)[1].split(",")[0].strip() for line in lines]
    ort.set_default_logger_severity(3)  # errors only
    ort.disable_telemetry_events()
    options = ort.SessionOptions()
    options.intra_op_num_threads = 4  # a fixed number: the same on a laptop and on a small board
    session = ort.InferenceSession(model, options, providers=["CPUExecutionProvider"])
    feed = {session.get_inputs()[0].name: prepare(path)}
    session.run(None, feed)  # the first run sets things up, so it is not timed
    start = time.perf_counter()
    scores = session.run(None, feed)[0][0]
    millis = (time.perf_counter() - start) * 1000
    chances = np.exp(scores - scores.max())
    chances /= chances.sum()
    for index in chances.argsort()[::-1][:3]:
        print(f"{round(float(chances[index]) * 100):3d} %  {labels[index]}")
    print(f"one prediction: {millis:.0f} ms")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
