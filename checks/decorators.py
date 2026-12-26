import contextlib
import io

seen = io.StringIO()
with contextlib.redirect_stdout(seen):
    assert timer(pow)(2, 5) == 32
    assert sum_nums() == 499999500000
    assert add(10, 20) == 30
assert "Duration" in seen.getvalue() and "Ran add with args: (10, 20)" in seen.getvalue()
assert [f.__name__ for f in (sum_nums, add, print_text)] == ["sum_nums", "add", "print_text"]
assert fibonacci(80) == 23416728348467685

calls = []


@cache
def counted(*args, **kwargs):
    calls.append((args, kwargs))
    return len(calls)


assert counted(a=1, b=2) == counted(b=2, a=1) == 1
assert counted(("a", 1)) != counted(a=1)
