.cells[] | select(.cell_type == "code") | .source | join("") | select(startswith("!") | not)
