FROM python:3.14.11-slim-trixie
ENV PYTHONUNBUFFERED=1 PIP_ROOT_USER_ACTION=ignore PIP_DISABLE_PIP_VERSION_CHECK=1
RUN pip install --no-cache-dir onnxruntime==1.32.0 numpy==2.5.5 pillow==13.0.0
# the two models and the list of 1000 names, each checked against its sha256
ADD --checksum=sha256:c0c3f76d93fa3fd6580652a45618618a220fced18babf65774ed169de0432ad5 \
  https://huggingface.co/onnxmodelzoo/mobilenetv2-12/resolve/23a2a25eaaa6fcd61865414c8a1acf13dda66b7a/mobilenetv2-12.onnx /models/
ADD --checksum=sha256:cc028fe6cae7bc11a4ff53cfc9b79c920e8be65ce33a904ec3e2a8f66d77f95f \
  https://huggingface.co/onnxmodelzoo/mobilenetv2-12-int8/resolve/b5c248f66acc836ca8893c58229b00d2520c388b/mobilenetv2-12-int8.onnx /models/
ADD --checksum=sha256:acf75ef0abe89694b19056e0796401068b459c457baa30335f240c7692857355 \
  https://raw.githubusercontent.com/onnx/models/c5cae0f1942c8d7727372c7b1f6b485aa39e4421/validated/vision/classification/synset.txt /models/
WORKDIR /app
COPY classify.py macaw.jpg ./
RUN chmod 644 /models/*
# the runtime wants a home folder it can write to
ENV HOME=/tmp
USER nobody
