"""Train a small model on the iris flowers and save it to model.joblib."""
import joblib
from sklearn.datasets import load_iris
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import train_test_split

flowers = load_iris()
x = flowers.data[:, 2:]  # petal length and petal width
x_train, x_test, y_train, y_test = train_test_split(x, flowers.target, random_state=42)

model = LogisticRegression().fit(x_train, y_train)
print(f"trained on {len(x_train)} flowers, tested on {len(x_test)}")
print(f"accuracy: {model.score(x_test, y_test):.2f}")
joblib.dump((model, list(flowers.target_names)), "model.joblib")
