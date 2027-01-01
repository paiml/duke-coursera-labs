# `make gate` is the definition of done. CI runs it on each pull request.
PYTHON ?= python3
SHELL_FILES := $(sort $(wildcard scripts/*.sh labs/*/*.sh labs/*/*/*.sh demos/*.sh demos/*/*.sh))
DOCKERFILES := $(sort $(wildcard labs/*/Dockerfile))
CONTRACTS := $(sort $(wildcard contracts/*-v1.yaml))

LABS_WITH_TESTS := python-click-cli-cookbook python-data-engineering-cookbook flask-ml-azure-serverless

.PHONY: install gate test lint contracts shell readme hero smoke comply labs-readme protection notebooks kernels demos jobs steps receipts

install:
	$(PYTHON) -m pip install -r requirements-dev.txt

gate: lint test contracts shell readme jobs steps receipts

receipts:
	sh scripts/source-receipt.sh --self-test

lint:
	$(PYTHON) -m pylint --disable=R,C,import-error --ignore=test_app.py --recursive=y labs scripts
	$(PYTHON) -m black --check --line-length 100 labs tests scripts checks/pyspark

# First the falsifiers with coverage, then the tests that ship inside each lab.
# The starter test of the change microservice is red on purpose, see make smoke.
# Then the tests of the Bash lab, and a fault for each of them, which must turn it red.
test:
	$(PYTHON) -m pytest -q
	@for d in $(LABS_WITH_TESTS); do (cd labs/$$d && $(PYTHON) -m pytest -q -c /dev/null) || exit 1; done
	./labs/regex-search/tests/run.sh
	./labs/regex-search/tests/falsify.sh

# Each contract is valid, and each falsifier it names is a test that exists.
contracts:
	@for f in $(CONTRACTS); do pv validate -q $$f || exit 1; done
	sh scripts/falsifiers.sh

shell:
	@for f in $(SHELL_FILES) $(DOCKERFILES); do sh scripts/bashrs-gate.sh $$f || exit 1; done

readme:
	pv-readme --check

# The gate is the one required check of main: it must need every job of ci.yml.
jobs:
	sh scripts/gate-needs.sh

steps:
	sh scripts/steps.sh

# A learner's walk through each lab, in a fresh environment.
smoke:
	sh scripts/smoke.sh

# Each notebook in a new kernel. STACK is hosted (Python 3.7) or current (Python 3.12).
STACK ?= current
notebooks:
	$(PYTHON) -m pip install -q -r checks/stacks/$(STACK).txt
	$(PYTHON) -m pytest -q -c /dev/null tests/notebooks

# The code behind the lesson films: each demo runs again and its output is compared with what the film shows.
demos:
	sh demos/check.sh
	sh demos/cloud-shell/checkout.sh

# The Julia and R notebooks run in containers.
kernels:
	sh scripts/kernels.sh

comply:
	pmat comply check --failures-only

# main is protected: a pull request with a green gate is the only way in.
protection:
	gh api repos/paiml/duke-coursera-labs/branches/main/protection --jq '.required_status_checks.contexts[]' | grep -qx gate

# rmedia is not public, so these two run on a build host before a release.
labs-readme:
	@for d in labs notebooks lessons; do rmedia readme validate $$d && rmedia readme check $$d || exit 1; done

hero:
	rmedia svg-lint docs/hero.svg
	rmedia svg2png docs/hero.svg docs/hero.png
	sha256sum docs/hero.svg docs/hero.png > docs/hero.sha256
