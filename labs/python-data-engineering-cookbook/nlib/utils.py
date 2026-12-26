"""Find the functions in nlib.appliable, so a new one needs no registration."""

import inspect

from nlib import appliable


def plugins_map():
    """Return the appliable functions by name."""
    return {
        name: function
        for name, function in inspect.getmembers(appliable, inspect.isfunction)
        if function.__module__ == appliable.__name__
    }


def appliable_functions():
    """Return the names of the appliable functions, sorted."""
    return sorted(plugins_map())
