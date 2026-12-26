rows = connection.execute("SELECT medal, athlete FROM results").fetchall()
assert len(rows) == 3 and dict(rows) == scraped_data == json.load(open("1992_results.json"))
assert open("1992_results.csv", newline="").read().count("\n") == 4
# The notebook can run again: the table starts empty.
exec(next(cell for cell in In if "DROP TABLE" in cell))
assert connection.execute("SELECT COUNT(*) FROM results").fetchone() == (0,)
