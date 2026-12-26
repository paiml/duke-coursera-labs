"""Functions that reduce one group of values to one number."""

import numpy


def npsum(values):
    """Sum of the group."""
    return numpy.sum(values)


def npmedian(values):
    """Median of the group."""
    return numpy.median(values)
