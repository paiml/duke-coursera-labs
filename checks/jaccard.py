assert jaccard_index(taylor["followers"], cara["followers"]) == 2 / 5
assert jaccard_index(taylor["followers"], travis["followers"]) == 1 / 6
assert jaccard_index(set(), set()) == 0
assert jaccard_index({1}, {1}) == 1
