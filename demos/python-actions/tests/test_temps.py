from temps import to_celsius


def test_freezing():
    assert to_celsius(32) == 0.0


def test_body():
    assert to_celsius(98.6) == 37.0
