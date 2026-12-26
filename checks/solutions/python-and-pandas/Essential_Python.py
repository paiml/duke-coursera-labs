# cell 2
import random

numbers = [random.randint(1, 5) for _ in range(10)]
numbers

# cell 4
if 4 in numbers:
    print(f"{numbers.count(4)} fours found")
else:
    print("No fours found")

# cell 6
numbers.sort()
numbers

# cell 8
numbers.reverse()
numbers

# cell 10
a, *b, c = numbers
print(a)
print(b)
print(c)

# cell 12
unique_numbers = set(numbers)
unique_numbers

# cell 14
number_records = {'numbers': numbers, 'unique_numbers': unique_numbers}
number_records
