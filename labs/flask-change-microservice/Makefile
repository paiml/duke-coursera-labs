.PHONY: install lint test run all

install:
	python3 -m pip install --upgrade pip
	python3 -m pip install -r requirements.txt

lint:
	python3 -m pylint --disable=R,C app.py

test:
	python3 -m pytest -vv --cov=app test_app.py

run:
	python3 app.py

all: install lint test
