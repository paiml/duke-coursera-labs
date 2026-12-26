from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import train_test_split

X_train, X_test, y_train, y_test = train_test_split(
    features, target, test_size=0.3, random_state=0, stratify=target
)
model = RandomForestClassifier(n_estimators=200, random_state=0).fit(X_train, y_train)
accuracy = model.score(X_test, y_test)
