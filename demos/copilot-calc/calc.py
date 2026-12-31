# A small command-line calculator built with the Click library.
import click


@click.group()
def cli():
    """A small calculator."""


@cli.command()
@click.argument("x", type=int)
@click.argument("y", type=int)
def add(x, y):
    """Add two integers."""
    click.secho(x + y, fg="green")


@cli.command()
@click.argument("x", type=int)
@click.argument("y", type=int)
def subtract(x, y):
    """Subtract two integers."""
    click.secho(x - y, fg="green")


if __name__ == "__main__":
    cli()
