# a command line calculator with click: add and subtract, printed in color
import click


@click.group()
def cli():
    """A small calculator."""


@cli.command()
@click.argument("x", type=int)
@click.argument("y", type=int)
def add(x, y):
    """Add two numbers."""
    click.secho(x + y, fg="green")


@cli.command()
@click.argument("x", type=int)
@click.argument("y", type=int)
def subtract(x, y):
    """Subtract the second number from the first."""
    click.secho(x - y, fg="red")


if __name__ == "__main__":
    cli()
