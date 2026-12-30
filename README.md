---
schema_version: "1.0"
kind: library
entrypoints: [labs, notebooks, lessons, Makefile]
contract_count: 12
---

<!-- CONTRACT_COUNT_START -->12<!-- CONTRACT_COUNT_END -->

# Duke Coursera labs

![The labs pass five gates and become the lab that a learner opens](docs/hero.png)

The code of the hands-on labs in the Duke courses on Coursera. A release tag of this
repository is copied into the Coursera lab, so what CI tests is what a learner opens.

- [`labs/`](labs): applications and services.
- [`notebooks/`](notebooks): Jupyter notebooks in Python, Julia, R and Spark.
- [`lessons/`](lessons): the lesson folders of the Python courses.
- [`patches/`](patches): repairs for repositories that belong to other people.
- [`demos/`](demos): the code behind lesson films. CI runs each `demo.sh` again and compares with its `commands.out`.

## The labs

| Lab | Course | What was broken |
|---|---|---|
| [`flask-change-microservice`](labs/flask-change-microservice) | Cloud Virtualization, Containers and APIs | Flask did not start. 1.15 dollars became 1.14. |
| [`docker-flask-locust`](labs/docker-flask-locust) | Cloud Virtualization, Containers and APIs | Flask and Locust did not start. The container used the wrong port. |
| [`python-click-cli-cookbook`](labs/python-click-cli-cookbook) | Cloud Data Engineering | A typo stopped the install. 1.15 dollars became 1.14. |
| [`python-data-engineering-cookbook`](labs/python-data-engineering-cookbook) | Cloud Data Engineering | A typo stopped the install. A module was listed as a function. |
| [`flask-ml-azure-serverless`](labs/flask-ml-azure-serverless) | Cloud Machine Learning Engineering and MLOps | The model did not load. Each house got the same price. |
| [`regex-search`](labs/regex-search) | Linux and Bash | It used a novel that is still under copyright. It counted "Sunday" as the word "sun". |
| [`reverse-string`](labs/reverse-string) | Linux and Bash | The script lost its last word. |
| [`python-elo`](labs/python-elo) | Local LLMs, Databricks to Local LLMs | The second rating used the new value of the first one. |
| [`debug-generators`](labs/debug-generators) | Cloud Data Engineering | The lab had no program to debug. |
| [`phrase-repeater`](labs/phrase-repeater) | Linux and Bash, Bash project, GenAI on AWS | The option after `--reverse` was lost. |
| [`mlflow-project`](labs/mlflow-project) | MLOps Tools: MLflow and Hugging Face | MLflow was missing. The error limit did nothing. |

## The notebooks and lessons

| Folder | What was broken |
|---|---|
| [`covid-eda`](notebooks/covid-eda) | It looked back from today, but the data ends in March 2023. The plots were empty or stopped with an error. The ten states with the most deaths were counted three times each. |
| [`julia-elo`](notebooks/julia-elo), [`r-elo`](notebooks/r-elo) | The second rating used the new value of the first one, so points appeared from nothing. In R the result of the match had no effect. |
| [`pipeline`](notebooks/pipeline) | The pipeline changed its raw data. Age 45 was in the group "over 45". |
| [`decorators`](notebooks/decorators) | The timer lost the arguments and the result, and stopped after `import time`. |
| [`pandas-challenge`](notebooks/pandas-challenge) | The label "United States" was not at the United States. |
| [`over-under-fitting`](notebooks/over-under-fitting) | The plot of the overfit model hid the overfit. |
| [`linear-regression`](notebooks/linear-regression) | The conclusion said that cross-validation improves a model. |
| [`python-statements`](notebooks/python-statements) | "All capital" used `capitalize()`. Three names had a leading space. |
| [`winning-season`](notebooks/winning-season) | The class names were in the wrong order. |
| [`polars`](notebooks/polars), [`housing-clusters`](notebooks/housing-clusters) | They stopped with the versions of today. |
| [`python-and-pandas`](notebooks/python-and-pandas) | An exercise asked for `DataFrame.append()`, which pandas 2 removed, and another one for `np.object`. Now each of the 12 notebooks with gaps has a self-check. |
| [`text-cells`](notebooks/text-cells) | Bold and italic were swapped, and a list was not a list. |
| [`big-o`](notebooks/big-o) | The curves had two different axes with the same name. |
| [`fruit-prices`](notebooks/fruit-prices) | The summary for each fruit was a summary of all fruits. |
| [`python-classes`](notebooks/python-classes) | It named a special method that does not exist. |
| [`pyspark`](notebooks/pyspark) | One step had no cell. |
| [`introduction-to-python`](lessons/introduction-to-python) | The nested list comprehension had its loops in the wrong order. One folder was missing. |
| [`pandas-and-numpy`](lessons/pandas-and-numpy) | A plot of a text column and a copy to the clipboard stopped with an error. |
| [`python-testing`](lessons/python-testing) | Removed names in unittest and pytest, and a command for a file that does not exist. |
| [`python-cli.patch`](patches/python-cli.patch) | `pyproject.toml` was not valid, so pip and pytest stopped. |
| [`python-scripting.patch`](patches/python-scripting.patch) | The list of the four largest files had five entries. |
| [`mapping-data.patch`](patches/mapping-data.patch) | A list comprehension had its loops in the wrong order. Reading JSON was called serializing. |
| [`scrapy-xpath.patch`](patches/scrapy-xpath.patch) | The notebook could not run twice. |
| [`python-functions-and-classes.patch`](patches/python-functions-and-classes.patch) | The decorator notebook was empty. |

## Quick start

These are the commands that [CI](.github/workflows/ci.yml) runs:

```bash
make install
```

```bash
make gate
```

```bash
make smoke
```

```bash
make notebooks
```

```bash
make kernels
```

You need Python 3.8 to 3.11, and for the gate also `pv`, `pv-readme` and `bashrs`.

## The gate

1. **Tests.** 100 % of the lines and branches in `labs/`, with pytest.
2. **Contracts.** Each promise is in [`contracts/`](contracts) with the test that would
   prove it wrong. [`pv`](https://github.com/paiml/aprender) checks the contracts, and
   `scripts/falsifiers.sh` checks that each named test exists.
3. **Shell.** [`bashrs`](https://github.com/paiml/bashrs) finds no error and no warning in
   a script or a Dockerfile. Base images are pinned by digest.
4. **README.** `pv-readme` checks this file against the SHACL shape in
   [`contracts/readme-root.yaml`](contracts/readme-root.yaml). The files in `labs/` are
   generated by rmedia from `course.toml` and `example.toml`.
5. **Walk.** `make smoke` does each lab from the first command to the last one, in a new
   environment, on two versions of Python. The starter test that a learner must repair has
   to fail first and pass after the repair.

The notebooks have a sixth gate: `make notebooks` runs each one in a new kernel, with the
versions of the Coursera image on Python 3.7 and with the versions of today on Python 3.12.
Then a file in [`checks/`](checks) asks for facts about the result. A cell may raise an
error only if the lesson plans it. `make kernels` does the same for Julia, R and Spark.

[`pmat comply`](https://github.com/paiml/paiml-mcp-agent-toolkit) checks the repository
itself.

## Release

1. `make smoke` and `make gate` are green on `main`. Tag the commit.
2. Open the lab in the Coursera Lab Manager and run [`scripts/deploy.sh`](scripts/deploy.sh)
   in its terminal, or [`scripts/deploy_jupyter.py`](scripts/deploy_jupyter.py) in a
   Jupyter lab. It replaces the files with the files of the tag and writes `VERSION`.
3. Press "Publish lab". Then walk the lab as a learner.

`scripts/lock.sh` writes the lock files. Each lab pins its indirect packages too, because
the old labs broke when those moved on.

## The housing data

The machine learning lab uses the Boston housing set of 1978 without its column `B`.
That column encoded race, and scikit-learn removed the set for this reason. The service
still accepts the old payload and ignores the column.

## Licence

MIT. See [LICENSE](LICENSE). The labs began as separate repositories by Noah Gift and
Alfredo Deza. The patches change code that has no licence, so only the changes are here.
