assert catalog.get_dataset("dataset1") == {"size": 500, "type": "image"}
assert catalog.get_dataset("absent") is None
try:
    catalog.add_dataset("dataset1", {})
    raise AssertionError("the catalog took a name twice")
except ValueError as error:
    assert "dataset1" in str(error)
