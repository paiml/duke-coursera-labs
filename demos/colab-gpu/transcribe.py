# Speech to text with Whisper. jfk.flac is eleven seconds of a public speech.
import soundfile
import soxr
import torch
from transformers import pipeline

device = 0 if torch.cuda.is_available() else -1
print("device:", "GPU" if device == 0 else "CPU")
transcribe = pipeline(
    "automatic-speech-recognition",
    model="openai/whisper-tiny.en",
    revision="87c7102498dcde7456f24cfd30239ca606ed9063",
    device=device,
)
audio, rate = soundfile.read("jfk.flac")
if audio.ndim > 1:
    audio = audio.mean(axis=1)  # two channels to one
print(f"seconds of audio: {len(audio) / rate:.0f}")
speech = soxr.resample(audio, rate, 16000)  # the model hears 16,000 samples a second
print(transcribe({"raw": speech, "sampling_rate": 16000})["text"].strip())
