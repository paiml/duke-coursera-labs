from platform import python_version


def test_python_is_314():
    assert python_version().startswith("3.14.")
