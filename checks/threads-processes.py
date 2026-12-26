assert len(threads) == 5 and not any(thread.is_alive() for thread in threads)
assert not multiprocessing.active_children() or len(multiprocessing.active_children()) == 1
