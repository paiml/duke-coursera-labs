# cell 1
1 + 3

# cell 3
def add_one_mod_three(input_num):
    return (input_num + 1) % 3

# cell 5
assert add_one_mod_three(14) == 0

# cell 7
dir_contents = !ls

# cell 9
print(dir_contents)
assert "Code.Cells.ipynb" in dir_contents
