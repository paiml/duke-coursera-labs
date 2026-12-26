# The code of a notebook, one cell after the other.
.cells[] | select(.cell_type == "code") | .source | join("") + "\n"
