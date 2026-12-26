"""The Elo lab: what one fighter gains, the other one loses."""

import itertools
import runpy

import pytest


@pytest.fixture(name="elo")
def fixture_elo(load):
    """The module of the lab."""
    return load("python-elo", "elo")


def test_falsify_elo_001_the_sum_of_the_ratings_does_not_change(elo):
    """For each result and each pair of ratings. The old code failed for equal ratings."""
    for one, two in itertools.product((1000, 1500, 1523.5, 2400), repeat=2):
        for result in elo.SCORES:
            first, second = elo.Fighter("a", one), elo.Fighter("b", two)
            first.update_rating(second, result)
            assert first.rating + second.rating == pytest.approx(one + two)


def test_falsify_elo_002_known_values_and_symmetry(elo):
    """An upset moves more points, and both views of one match agree."""
    strong, weak = elo.Fighter("a", 1900), elo.Fighter("b", 1500)
    assert strong.expected_score(weak) == pytest.approx(10 / 11)
    strong.update_rating(weak, "loss")
    assert strong.rating == pytest.approx(1900 - 500 / 11)
    other, winner = elo.Fighter("a", 1900), elo.Fighter("b", 1500)
    winner.update_rating(other, "win")
    assert winner.rating == pytest.approx(weak.rating)
    even = elo.Fighter("a"), elo.Fighter("b")
    even[0].update_rating(even[1], "draw")
    assert [fighter.rating for fighter in even] == [1500, 1500]


def test_the_program_prints_both_ratings(elo, capsys):
    """The lab asks the learner to compare them."""
    runpy.run_path(elo.__file__, run_name="__main__")
    output = capsys.readouterr().out
    assert "Rating: 1475.0" in output and "Rating: 1525.0" in output
