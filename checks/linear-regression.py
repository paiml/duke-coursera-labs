assert not df.isnull().values.any() and len(df) == 1033
assert 0.2 < r_squared < 0.3
assert abs(scores.mean() - r_squared) < 0.05
assert len(X_test) + len(X_train) == len(df)
