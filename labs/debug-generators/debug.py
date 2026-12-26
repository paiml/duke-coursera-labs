"""Yield random attack moves, one at a time."""

import random


def lazy_return_random_attacks():
    """Yield an attack each time that the caller asks for one."""
    attacks = {
        "kimura": "upper_body",
        "arm_triangle": "upper_body",
        "knee_bar": "lower_body",
    }
    while True:
        attack = random.choice(list(attacks))
        yield attack, attacks[attack]


def main():
    """Ask the generator for five attacks."""
    stream = lazy_return_random_attacks()
    for number in range(5):
        attack, body_part = next(stream)
        print(f"{number}: {attack} is an attack on the {body_part}")


if __name__ == "__main__":
    main()
