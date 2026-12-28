install:
	pip install -q -r requirements.txt

format:
	ruff format .

lint:
	ruff check .

test:
	pytest -q -p no:cacheprovider

all: install lint test
