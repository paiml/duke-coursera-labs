FROM python:3.14.11-slim-trixie
ENV PYTHONUNBUFFERED=1 TORCH_HOME=/app/torch PIP_ROOT_USER_ACTION=ignore PIP_DISABLE_PIP_VERSION_CHECK=1
WORKDIR /app
RUN pip install --no-cache-dir torch==2.16.0 torchvision==0.29.2 --index-url https://download.pytorch.org/whl/cpu
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
# the model is put into the image, so the service downloads nothing when it starts
RUN python -c "from torchvision.models import mobilenet_v3_large as m, MobileNet_V3_Large_Weights as w; m(weights=w.IMAGENET1K_V2)"
COPY app.py .
RUN useradd --no-create-home app
USER app
EXPOSE 8080
CMD ["uvicorn", "app:app", "--host", "0.0.0.0", "--port", "8080"]
