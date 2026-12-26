count, largest = cursor.execute("SELECT COUNT(*), MAX(bytes) FROM files").fetchone()
assert (count, largest) == (len(files), max(size for _, size in files))
