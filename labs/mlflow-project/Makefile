.PHONY: install explore server register serve

install:
	python3 -m pip install --upgrade pip
	python3 -m pip install -r requirements.txt

explore:
	cd exploratory && python3 -m mlflow run . --env-manager=local -P filename=carriage.csv

server:
	python3 -m mlflow server --backend-store-uri sqlite:///mlflow.db --default-artifact-root ./artifacts --host 127.0.0.1 --port 5000

register:
	python3 register/register_model.py

serve:
	MLFLOW_TRACKING_URI=http://127.0.0.1:5000 python3 -m mlflow models serve --model-uri models:/wine-rating@champion --env-manager=local --port 5001
