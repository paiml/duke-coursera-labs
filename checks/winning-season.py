assert set(target) == {0, 1} and len(features) == len(target)
assert [classes[winning_season(wins)] for wins in (42, 43)] == ["losing", "winning"]
assert not features.isnull().values.any()
