assert fruit_means.round(2).to_dict() == {"apple": 1.18, "banana": 1.74, "orange": 1.44}
assert set(apples["fruit"]) == {"apple"} and list(apples["year"]) == sorted(apples["year"])
