# cell 2
squares = [x**2 for x in range(16)]
squares

# cell 4
fours = [x for x in range(21) if x % 4 == 0]
fours

# cell 6
def foo_moo():
    i = 0
    while True:
        if i % 5 == 0:
            yield "foo"
        else:
            yield "moo"
        i += 1


fm = foo_moo()

for _ in range(11):
    print(next(fm))

# cell 8
name = 'hannah'
items = zip(list(name), list(range(len(name))))

positions = {x: y for x, y in items}
positions
