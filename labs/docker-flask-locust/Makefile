.PHONY: install lint run load all

install:
	python3 -m pip install --upgrade pip
	python3 -m pip install -r requirements.txt

lint:
	python3 -m pylint --disable=R,C app.py

run:
	python3 app.py

load:
	locust -H http://127.0.0.1:5000 -f locustfile.py

all: install lint
