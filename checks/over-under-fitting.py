line = LinearRegression().fit(X, y)
assert line.score(X, y) < 0.8
assert model.score(X, y) > 0.999
swing = model.predict(grid)
assert swing.max() > max(y) or swing.min() < min(y)
