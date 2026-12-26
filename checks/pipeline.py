assert raw_data == [
    {"name": "John", "age": 20},
    {"name": "Sarah", "age": 34},
    {"name": "Mike", "age": 55},
]
rows = transform(extract(raw_data))
assert [row["age_group"] for row in rows] == ["under 30", "30-45", "over 45"]
ages = [29, 30, 45, 46]
assert [get_age_group(age) for age in ages] == ["under 30", "30-45", "30-45", "over 45"]
