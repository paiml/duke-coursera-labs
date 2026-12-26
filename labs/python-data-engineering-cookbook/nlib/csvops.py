"""Read a CSV file and group it."""

import pandas as pd


def ingest_csv(data):
    """Return the CSV file as a data frame."""
    return pd.read_csv(data)


def list_csv_column_names(data):
    """Return the column names of the CSV file."""
    return list(ingest_csv(data).columns.values)


def aggregate_column_name(data, groupby_column_name, apply_column_name):
    """Return the sum of one column for each group."""
    return ingest_csv(data).groupby(groupby_column_name)[apply_column_name].sum()


def group_by_operations(data, groupby_column_name, apply_column_name, func):
    """Return func(values) for each group."""
    return ingest_csv(data).groupby(groupby_column_name)[apply_column_name].apply(func)
