"""Falsifiers of contracts/demos-rust-v1.yaml for the four Rust demos."""

import json
import os
import re
import shutil
import subprocess
from pathlib import Path

DEMOS = Path(__file__).resolve().parent.parent / "demos"


def _sed_once(text, pattern, repl):
    out, count = re.subn(pattern, repl, text)
    assert count == 1, f"expected 1 match for {pattern!r}, got {count}"
    return out


def _cargo_test(demo, tmp_path):
    if not shutil.which("cargo"):
        return
    work = tmp_path / demo.name
    shutil.copytree(demo, work)
    env = {**os.environ, "CARGO_TARGET_DIR": str(tmp_path / "target"), "CARGO_TERM_COLOR": "never"}
    res = subprocess.run(["cargo", "test", "-q"], cwd=work, env=env, capture_output=True, text=True)
    assert res.returncode == 0, res.stdout + res.stderr


def test_falsify_rst_001_copilot_rust_borrow_fix_and_crate(tmp_path):
    """One edit turns borrow_error.rs into borrow_fixed.rs, and the crate tests pass."""
    d = DEMOS / "copilot-rust"
    err, fixed = (d / "borrow_error.rs").read_text(), (d / "borrow_fixed.rs").read_text()
    assert err != fixed and _sed_once(err, r"&scores\[0\]", "scores[0]") == fixed
    toml = (d / "Cargo.toml").read_text().splitlines()
    assert {'path = "first_suggestion.rs"', 'path = "borrow_fixed.rs"', "[workspace]"} <= set(toml)
    out = (d / "commands.out").read_text().splitlines()
    assert "$ rustc borrow_error.rs" in out and "first is 70, of 4" in out
    assert any(line.startswith("error[E0502]:") for line in out)
    _cargo_test(d, tmp_path)


def test_falsify_rst_002_codespace_rust_workspace_and_crate(tmp_path):
    """Cargo.toml excludes hello, devcontainer matches demo.sh, and tests pass."""
    d = DEMOS / "codespace-rust"
    dc = json.loads((d / ".devcontainer" / "devcontainer.json").read_text())
    m = re.search(r"^img=(\S+)$", (d / "demo.sh").read_text(), re.M)
    assert m and dc["image"] == m.group(1)
    assert "rust-lang.rust-analyzer" in dc["customizations"]["vscode"]["extensions"]
    toml = (d / "Cargo.toml").read_text().splitlines()
    assert {'path = "main.rs"', 'exclude = ["hello"]'} <= set(toml)
    assert len(re.findall(r"^\s*#\[test\]$", (d / "main.rs").read_text(), re.M)) == 2
    assert "test result: ok. 2 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out" in (
        (d / "commands.out").read_text().splitlines()
    )
    _cargo_test(d, tmp_path)


def test_falsify_rst_003_rust_setup_devcontainer_and_commands():
    """demo.sh uses the exact sha256-pinned devcontainer image and matches commands.out."""
    d = DEMOS / "rust-setup"
    img = json.loads((d / ".devcontainer" / "devcontainer.json").read_text())["image"]
    assert re.fullmatch(r"mcr\.microsoft\.com/devcontainers/rust:[^@]+@sha256:[0-9a-f]{64}", img)
    m = re.search(r"\b(mcr\.microsoft\.com/\S+)\b", (d / "demo.sh").read_text())
    assert m and m.group(1) == img
    inside = (d / "inside.sh").read_text()
    sed = re.search(r'sed -i "s/([^/]+)/([^/]+)/" src/main\.rs', inside)
    assert sed and "show 'cargo clippy'" in inside.splitlines()
    edited = _sed_once('println!("Hello, world!");', re.escape(sed.group(1)), sed.group(2))
    assert sed.group(2) in (d / "commands.out").read_text().splitlines()
    assert edited == f'println!("{sed.group(2)}");'


def test_falsify_rst_004_polars_lambda_clippy_fix_and_pins():
    """Both Clippy fixes apply cleanly, and tool checksums and crate pins stay strict."""
    d = DEMOS / "polars-lambda"
    fixed = _sed_once(
        (d / "steps" / "first-draft.rs").read_text(), r"cities\.len\(\) == 0", "cities.is_empty()"
    )
    fixed = _sed_once(fixed, r'return cities\.join\(", "\);', 'cities.join(", ")')
    main_rs = (d / "src" / "main.rs").read_text()
    assert all(
        b not in fixed and b not in main_rs
        for b in ("cities.len() == 0", 'return cities.join(", ");')
    )
    sha = re.fullmatch(r"([0-9a-f]{64})  (\S+)\n?", (d / "tools.sha256").read_text())
    assert sha and all(sha.group(2) in (d / s).read_text() for s in ("demo.sh", "prepare.sh"))
    toml = (d / "Cargo.toml").read_text()
    assert all(p in toml for p in ('"=1.5.1"', '"=0.55.2"', '"=1.55.1"', "[workspace]"))
    out = (d / "commands.out").read_text().splitlines()
    assert '{"summary":"Boston, Helsinki"}' in out and '{"summary":"none"}' in out
