.PHONY: install train lint test run all

install:
	python3 -m pip install --upgrade pip
	python3 -m pip install -r requirements.txt

train:
	python3 train.py

lint:
	python3 -m pylint --disable=R,C app.py train.py

test:
	python3 -m pytest -vv test_app.py

run: train
	python3 app.py

all: install train lint test
