"""One test for each helper."""
import fixed


def test_list_folder(tmp_path):
    (tmp_path / "a.txt").write_text("one\ntwo\n", encoding="utf-8")
    assert fixed.list_folder(str(tmp_path)) == "a.txt\n"


def test_first_line(tmp_path):
    (tmp_path / "a.txt").write_text("one\ntwo\n", encoding="utf-8")
    assert fixed.first_line(str(tmp_path / "a.txt")) == "one"
