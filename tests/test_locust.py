"""Falsifiers of contracts/load-test-v1.yaml."""

import sys
from types import SimpleNamespace

LAB = "docker-flask-locust"


def test_falsify_lod_001_the_visitor_asks_for_a_page_that_exists(load, monkeypatch):
    """The path that Locust loads is one that the service answers with 200.

    Locust patches the whole process when it is imported, so a stand-in takes its
    place here. scripts/smoke.sh runs the real Locust against the real service.
    """
    stand_in = SimpleNamespace(
        HttpUser=object, between=lambda low, high: (low, high), task=lambda f: f
    )
    monkeypatch.setitem(sys.modules, "locust", stand_in)
    visitor = load(LAB, "locustfile").WebsiteUser
    asked = []
    visitor.index(SimpleNamespace(client=SimpleNamespace(get=asked.append)))
    assert asked == ["/"]
    assert visitor.wait_time == (5, 15)
    answer = load(LAB, "app").app.test_client().get(asked[0])
    assert answer.status_code == 200 and answer.text == "Hello, World!"
