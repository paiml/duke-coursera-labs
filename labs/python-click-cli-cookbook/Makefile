.PHONY: install lint test format all

install:
	python3 -m pip install --upgrade pip
	python3 -m pip install -r requirements.txt

lint:
	python3 -m pylint --disable=R,C app.py

test:
	python3 -m pytest -vv --cov-report term-missing --cov=app test_app.py

format:
	python3 -m black *.py

all: install lint test
