#!/usr/bin/env python3
"""Command line tool for operations on CSV files."""
import click

import nlib
from nlib import csvops, utils


@click.version_option(str(nlib.__version__), prog_name="csvcli.py")
@click.group()
def cli():
    """CSV Operations Tool"""


@cli.command("cvsops")
@click.option("--file", required=True, type=click.Path(exists=True), help="Name of csv file")
@click.option("--groupby", required=True, help="GroupBy Column Name")
@click.option("--applyname", required=True, help="Apply Column Name")
@click.option(
    "--func",
    required=True,
    type=click.Choice(utils.appliable_functions()),
    help="Appliable Function",
)
def agg(file, groupby, applyname, func):
    """Operates on a groupby column in a csv file and applies a function

    Example: ./csvcli.py cvsops --file ext/input.csv --groupby last_name
    --applyname count --func npmedian
    """
    click.echo(f"Processing csvfile: {file} and groupby name: {groupby} and applyname: {applyname}")
    try:
        result = csvops.group_by_operations(
            data=file,
            groupby_column_name=groupby,
            apply_column_name=applyname,
            func=utils.plugins_map()[func],
        )
    except KeyError as error:
        names = ", ".join(csvops.list_csv_column_names(file))
        raise click.ClickException(f"No column {error}. The file has: {names}") from error
    click.echo(result)


@cli.command("listfuncs")
def listfuncs():
    """Lists functions that can be applied to a GroupBy Operation"""
    click.echo(f"Appliable Functions: {utils.appliable_functions()}")


if __name__ == "__main__":
    cli()
