"""Check a CSV file and log what is wrong with it to MLflow."""

import click
import mlflow
import pandas as pd


def line_breaks(frame):
    """Return (row, column) for each text field that contains a line break."""
    return [
        (index, column)
        for column in frame.columns
        for index, field in frame[column].items()
        if isinstance(field, str) and ("\n" in field or "\r" in field)
    ]


def unnamed_columns(frame):
    """Return the columns that have no name in the file."""
    return [name for name in frame.columns if str(name).startswith("Unnamed")]


def empty_columns(frame):
    """Return the columns without a single value."""
    return [name for name in frame.columns if frame[name].count() == 0]


@click.command()
@click.argument("log", type=bool)
@click.argument("max_errors", type=float)
@click.argument("filename", type=click.Path(exists=True))
def main(log, max_errors, filename):
    """Print each problem. Fail when there are more than MAX_ERRORS."""
    frame = pd.read_csv(filename)
    found = {
        "empty_columns": empty_columns(frame),
        "unnamed_columns": unnamed_columns(frame),
        "line_breaks": line_breaks(frame),
    }
    for name, items in found.items():
        for item in items:
            click.echo(f"Warning: {name}: {item}")
        if log:
            mlflow.log_metric(name, len(items))
    errors = sum(len(items) for items in found.values())
    click.echo(f"{errors} problem(s) in {filename}")
    if errors > max_errors:
        raise click.ClickException(f"More than {max_errors:g} problem(s)")


if __name__ == "__main__":
    main()  # pylint: disable=no-value-for-parameter
