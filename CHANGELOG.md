# Changelog

## Unreleased

- `demos/gemini-context`: a Rust crate with `outline.md` context for model-assisted development, checked again in CI.
- `demos/text-classify-gemini`: a text classification and evaluation demo over CSV messages, checked again in CI.
- `demos/agent-search`: an offline search tool demo for agentic workflows, checked again in CI.
- `demos/model-service`: a small model trained in the image build and served with FastAPI, checked again in CI.
- `demos/space-sync`: a summarizer with a Gradio page for a Hugging Face Space, run on a CPU in CI.
- `demos/semantic-kernel`: a prompt function and a plugin with Semantic Kernel 1.48.0 and an Azure deployment name, run against a stand-in.
- `demos/onnx-export`: a small classifier exported to ONNX with Optimum and compared with the original.
- `demos/pytorch-api`: a containerized PyTorch image-classification API tested locally, checked again in CI.
- `demos/edge-vision`: a small vision model running offline in a container, checked again in CI.
- `demos/big-o-royalties`, `demos/rstudio-databricks`, `demos/rust-assistant`, `demos/fastapi-express`, `demos/ecs-express`, `demos/dotnet-api`, `demos/dynamodb-scan`, `demos/code-review`: non-ML course demos folded and verified against CI.
- `demos/fastapi-service`: a FastAPI service built, pushed to a local registry, changed and pushed again, checked again in CI.
- `demos/assistant-check`: one task and one test to compare two coding assistants, checked again in CI.
- `demos/python-actions`: a GitHub Actions workflow that installs and tests a package on each supported Python
- `demos/rust-compliance`: a compliance report that names each problem once
- `labs/regex-search`: the exercises with more patterns, what each command prints and one solution, with tests in `make test`.
- `demos/repo-template`: a repository template with a dev container, a Makefile and a workflow, checked again in CI.
- `demos/foundry-openai`: a Foundry resource and model deployment in Bicep, built locally, and a client for the Azure OpenAI v1 address run against a stand-in.
- `demos/colab-gpu`: speech to text with Whisper and a small fine-tuning run, for a GPU in Colab; CI runs both on a CPU.
- `demos/polars-lambda`: a Lambda function in Rust that filters cities with Polars, tested and called on your own machine.
- `demos/spark-pipeline`: a small declarative pipeline on Spark and one query on its result, checked again in CI.
- `demos/azure-ai-ml`: an Azure Machine Learning client, the data file and a count of the public holidays dataset, without an account.
- `demos/delta-reliable`: a Delta table that refuses bad writes and keeps its older versions
- `demos/pandas-update`: add rows with concat and change cells of a DataFrame.
- `demos/airflow-backfill`: install Airflow 3 with its constraints file, start it and run a backfill.
- `demos/airflow-install`: install Airflow 3.4.1 into a virtual environment with its constraints file and start it.
- `demos/ssh-server`: a key, a connection and a file copy between two containers, and what an open key does.
- `demos/codespace-rust`: a codespace image for Rust; a small program built, run and tested in it.
- `demos/rust-setup`: a dev container for Rust and a first program in it, checked again in CI.
- CI runs the demos in four jobs, so that each stays inside its 30 minutes as demos are added.
- `demos/uc-volume`: read a file by its path with Spark: the same code for a Unity Catalog volume in a notebook and for a folder on your machine.
- `demos/mysql-queries`: the queries of the MySQL lesson on the Sakila sample database
- `demos/hf-cli`: the hf command without an account: who you are, what a repository holds, a download and the local cache.
- `demos/pytest-classes`: test classes with setup_method, teardown_method and a fixture
- `demos/python-scaffold`: the Python project scaffold lesson: install, lint, format and test with make, with no account.
- `demos/cargo-lambda`: a Lambda function in Rust, created, tested, called and built on your own machine.
- `demos/kiro-aws`: a pinned Kiro CLI release installed with a checked download, the sign-in options, and AWS command line tasks against a local stand-in.
- `demos/copilot-rust`: the two Copilot lesson files checked by the Rust compiler; the borrow error is fixed by one typed edit.
- `demos/gpu-check`: the recorded GPU run is made again, and the README says why an idle card does not read zero.
- `demos/gpu-check`: find the GPU, reach it from PyTorch and watch it work. CI, without a GPU, runs only the answers the scripts give there.
- `demos/colab-pipeline`: the notebook of the Colab lessons; its cells that need no GPU run in CI.
- The counts of the cloud shell demo are also checked in the checked-out copy, not only in a clone of main.
- Three Rust demos gained what their lessons also teach: a loop that ends on typed input, a move and a copy, and a function split so that a test can reach its private part.
- `demos/hugo-site`: the Hugo lessons: a pinned Hugo, a site with a theme, a draft, a local preview and the workflow that publishes it to GitHub Pages.
- `demos/flask-beanstalk`: the Beanstalk lesson up to the first step that needs an AWS account.
- `demos/terraform-gce`: the Terraform lesson up to the plan; no Google Cloud account is used.
- `demos/codespace-env`: a development environment described in devcontainer.json, built without an account.
- `demos/kiro-shell`: a pinned Kiro CLI and the two shell commands of the lesson; no sign-in is used.
- `demos/llamafile-quickstart`: a small llamafile on a normal CPU, checked again in CI.
- A demo with a model's answer now runs 4 times in the check, and each answer must be far enough from the next choice.
- `demos/borrowing`: the borrowing lesson in Rust.
- `demos/hf-space`: a summary app for a Gradio Space with a chat model, run on its own machine.
- `demos/loops` and `demos/private-tests`: the Rust commands of two more lessons.
- `demos/return-values` and `demos/while-loop`: the Rust commands of two lessons, checked again in CI.
- `make gate` is red when a job of the CI workflow is not in the needs of the `gate` job.
- `demos/polars-cli`: a Polars tool with one test that passes and one that fails, checked again in CI.
- The CI `gate` job runs even after a failed job, and is red unless every job it needs ended with success.
- `demos/cloud-shell`: the clone-and-run steps of a cloud shell lesson, checked again in CI.
- `demos/lambda-hello`: a Lambda function, run in the AWS runtime image and checked again in CI.
- `demos/qdrant-quickstart`: the Qdrant quick start over its REST API, checked again in CI.
- `demos/lambda-website`: a website made of one Python function, in the Lambda runtime image and behind a small local gateway, with no account.
- `demos/s3-lister-lambda`: a Lambda function in Rust made with Cargo Lambda, called on your own machine, changed and called again.

## 1.4.1 - 2026-12-26

- The rescue table has 9 values in each row now, so pandas no longer shifts the columns by one.
- `csv-linter` runs after an install. The package had no `__init__.py`, so the wheel was empty.
- `*` in a query means every column, not every row.

## 1.4.0 - 2026-12-26

- Three labs: Elo in Python, a program for the debugger, and the phrase repeater.

## 1.3.0 - 2026-12-26

- The deploy scripts go to the commit that a patch is made for. Some lab images hold an older one.

## 1.2.0 - 2026-12-26

- Two Bash labs. The search lab now uses Moby-Dick, which is in the public domain.
- 13 more notebook labs. Exercises have solutions in `checks/` and a self-check for the learner.
- The Spark notebooks run in a container.
- `scripts/deploy_jupyter.py` puts a release into a Jupyter lab and runs it there.

## 1.1.0 - 2026-12-26

- 18 notebook labs in Python, Julia and R, run on the hosted versions and on the versions of today.
- Three lesson folders of the Python courses, and patches for five upstream repositories.
- `scripts/deploy.sh` knows notebooks, lessons and patches.

## 1.0.0 - 2026-12-26

- Six broken Duke labs, repaired and tested in one repository.
