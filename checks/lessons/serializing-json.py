with open("sample_data/wine_names.json") as f:
    assert json.load(f) == names_only
assert json.loads(data_as_json) == grape_data
