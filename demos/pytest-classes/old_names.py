"""The old name: pytest 8 and later no longer call a method named setup."""


class TestOldNames:
    def setup(self):
        self.stack = ["first"]

    def test_starts_with_one_item(self):
        assert self.stack == ["first"]
