assert [smart_multiply_by_100(value) for value in (1, 5, 6)] == [100, 500, 6]
assert set(iris["sepal_category"]) == {"big", "small"}
assert (iris["100x_sepal_length"] == iris["sepal_length"] * 100).all()
assert my_attack() == "upper_body" and attack_location("bear hug") == "Unknown"
