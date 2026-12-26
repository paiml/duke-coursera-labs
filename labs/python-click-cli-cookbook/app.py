#!/usr/bin/env python3
"""Command line tool that turns an amount of money into coins."""
import click

COINS = ((25, "quarters"), (10, "dimes"), (5, "nickels"), (1, "pennies"))


def change(amount):
    """Return the fewest coins for a dollar amount, largest coin first."""
    # round() matters: 1.15 * 100 is 114.99999999999999, and int() drops a cent.
    cents = round(amount * 100)
    result = []
    for value, name in COINS:
        number, cents = divmod(cents, value)
        if number:
            result.append({number: name})
    return result


@click.command()
@click.option(
    "--amount",
    type=click.FloatRange(min=0),
    prompt="Amount",
    help="Creates change for dollar and cents value:  i.e. 1.34",
)
def make_change(amount):
    """Gives Correct Change"""
    click.echo(click.style(f"Change for {amount}:", fg="red"))
    for correct_change in change(amount):
        for num, coin in correct_change.items():
            click.echo(click.style(f"{coin}: {num}", fg="green"))


if __name__ == "__main__":
    make_change()  # pylint: disable=no-value-for-parameter
