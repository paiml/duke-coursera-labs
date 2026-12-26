.PHONY: install lint test format all

install:
	python3 -m pip install --upgrade pip
	python3 -m pip install -r requirements.txt

lint:
	python3 -m pylint --disable=R,C nlib csvcli.py

test:
	python3 -m pytest -vv --cov-report term-missing --cov=nlib tests

format:
	python3 -m black nlib/*.py csvcli.py tests/*.py

all: install lint test
