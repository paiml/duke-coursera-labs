assert results == [1, 4, 9, 16] and reduce_func(results) == 30
assert not multiprocessing.active_children()
