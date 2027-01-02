install:
	pip install -q -r requirements-dev.txt

lint:
	ruff check .

test:
	pytest -q -p no:cacheprovider

all: install lint test
