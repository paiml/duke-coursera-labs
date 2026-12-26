assert len(x_history) == 11
assert abs(x - 5 * 0.8**10) < 1e-12
step = 1e-6
assert all(abs((f(v + step) - f(v - step)) / (2 * step) - df(v)) < 1e-6 for v in (-3, 0, 2))
