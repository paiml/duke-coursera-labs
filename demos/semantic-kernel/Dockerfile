# The packages of the demo. The image is built with a network; the demo then runs with none.
FROM python:3.12.16-bookworm
COPY requirements.txt /tmp/requirements.txt
RUN pip install -q --no-cache-dir --root-user-action=ignore --disable-pip-version-check -r /tmp/requirements.txt
COPY . /work
