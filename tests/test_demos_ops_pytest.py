"""Falsifiers for demos/ssh-server, demos/kiro-aws, and demos/pytest-classes."""

import ast, csv, hashlib, os, re, shlex, subprocess, sys
from pathlib import Path

DEMOS = Path(__file__).resolve().parent.parent / "demos"
HEX64 = re.compile(r"^[0-9a-f]{64}$")
KV = re.compile(r"^(\w+)\s*=\s*(.+)$", re.M)

# sha256 of what a real `sh demo.sh` printed (30 Dec 2026), after the demo's leave-out.sed, which hides only
# the upload date and time of kiro-aws and the run times of pytest-classes. A new value comes from a new real run.
RECORDED = {
    "ssh-server": "be2ece916f4a062d07ce5cad09a1a17861df230ba54174792d6f51e99052a1e2",
    "kiro-aws": "21d6bef4d70dd82b500dfb274049690b3ded49e0c4e78c153c99d81d92d6944d",
    "pytest-classes": "590b10c934e82d7a3b4464266b4c9ae1820bc3f00d851f8b1852f1fef1bf2f16",
}


def _lines(path):
    raw = path.read_text(encoding="utf-8").splitlines()
    return [s for s in (ln.strip() for ln in raw) if s and not s.startswith("#")]


def _sh(path):
    """The words of each command line of a shell script, continued lines joined."""
    joined = "\n".join(_lines(path)).replace("\\\n", " ").splitlines()
    return [t for s in joined for t in [shlex.split(s, comments=True)] if t]


def _sha(demo):
    rules = DEMOS / demo / "leave-out.sed"
    how = ["-f", str(rules)] if rules.exists() else ["-e", ""]
    cmd = ["sed", *how, str(DEMOS / demo / "commands.out")]
    return hashlib.sha256(subprocess.run(cmd, capture_output=True, check=True).stdout).hexdigest()


def _shown(demo):
    """The commands that commands.out shows."""
    text = (DEMOS / demo / "commands.out").read_text(encoding="utf-8")
    return [s[2:] for s in text.splitlines() if s.startswith("$ ")]


def _typed(demo, *scripts):
    """The commands that the scripts print and run: `show CMD`, or a printf of a `$ CMD` line."""
    out = []
    for line in (s for name in scripts for s in _lines(DEMOS / demo / name)):
        if line.startswith(("show ", "if show ")):
            word = shlex.split(line[line.index("show ") + 5 :])[0]
            out.append(word.rstrip(";").replace("\\$", "$"))
        elif line.startswith("printf '$ "):
            words = shlex.split(line)
            if words[2:] != ["$1"]:
                cmd = words[1].replace("\\n", "")[2:]
                out.append(cmd.replace("%s", words[2]) if words[2:] else cmd)
    return out


def _cats(demo):
    """Each `cat FILE` of a file of the demo shows that file."""
    for cmd, out in _blocks(DEMOS / demo / "commands.out"):
        if cmd.startswith("cat ") and (DEMOS / demo / cmd[4:]).is_file():
            text = (DEMOS / demo / cmd[4:]).read_text(encoding="utf-8")
            assert out == [s for s in text.splitlines() if s], cmd


def _blocks(path):
    out = []
    for ln in path.read_text(encoding="utf-8").splitlines():
        if ln.startswith("$ "):
            out.append((ln[2:], []))
        elif out and ln:
            out[-1][1].append(ln)
    return out


def _val(raw):
    if len(raw) >= 2 and raw[0] == raw[-1] and raw[0] in ("'", '"'):
        return ast.literal_eval(raw) if raw[0] == '"' else raw[1:-1]
    return int(raw) if raw.isdigit() else raw


def _steps(path):
    body = "\n".join(_lines(path))
    chunks = [c.split("\n[", 1)[0] for c in body.split("[[step]]")[1:]]
    return [{k: _val(v) for k, v in KV.findall(c)} for c in chunks]


def _flag(toks, flag, val):
    idx = [i for i, t in enumerate(toks) if t == flag]
    return bool(idx) and all(i + 1 < len(toks) and toks[i + 1] == val for i in idx)


def _check_seq(cmds, imap, seq):
    pw = [i for i, c in enumerate(cmds) if "PasswordAuthentication no" in c]
    order = [pw[0], *(imap[c][0] for c in seq)]
    assert all(a < b for a, b in zip(order, order[1:]))


def _check_kiro_inputs(d):
    pairs = [ln.split("  ") for ln in _lines(d / "tools.sha256")]
    assert pairs and all(len(p) == 2 and HEX64.match(p[0]) and p[1].strip() == p[1] for p in pairs)
    assert "kirocli-x86_64-linux.zip" in {p[1] for p in pairs}
    with (d / "data" / "orders.csv").open(encoding="utf-8", newline="") as fh:
        rdr = csv.DictReader(fh)
        rows = list(rdr)
    assert rdr.fieldnames == ["id", "total"] and rows
    assert all(None not in r and int(r["id"]) > 0 and int(r["total"]) > 0 for r in rows)


def _check_download(path, check, unpack):
    """Every archive is checked after download and before unpacking, and bad sums stop."""
    s = _lines(path)
    at = lambda want: [i for i, ln in enumerate(s) if re.match(want, ln)]
    got = [
        i for i, ln in enumerate(s) if re.search(r"\b(?:curl|wget)\b", ln) and "127.0.0.1" not in ln
    ]
    sums, opened = at(check), at(r"unzip ")
    bad_e = r"\bset\s+\+[A-Za-z]*e[A-Za-z]*\b|\bset\s+\+o\s+errexit\b"
    assert "set -eu" in s and not any(re.search(bad_e, ln) for ln in s)
    assert got and len(got) == len(sums) == len(opened)
    assert s.index("set -eu") < sums[0]
    assert all(g < c < o and re.search(unpack, s[o]) for g, c, o in zip(got, sums, opened))


def _check_moto_flags(toks):
    assert _flag(toks, "-H", "127.0.0.1") and _flag(toks, "-p", "15056")
    bad = ("--host", "--port")
    assert not any(w.startswith(bad) for w in toks)
    assert not any(len(w) > 2 and w[:2] in ("-H", "-p") for w in toks)


def _check_kiro_shell_endpoints(d):
    for sh in sorted(d.glob("*.sh")):
        raw = "\n".join(_lines(sh))
        assert "AWS_IGNORE_CONFIGURED_ENDPOINT_URLS" not in raw, sh.name
        assert "--endpoint-url" not in raw, sh.name
        non_fmt = "\n".join(ln for ln in _lines(sh) if not ln.startswith("printf "))
        found = re.findall(r"\bAWS_ENDPOINT_URL\w*=\S*", non_fmt)
        assert all(w.rstrip("'\"") == "AWS_ENDPOINT_URL=http://127.0.0.1:15056" for w in found)
    tasks = _sh(d / "tasks.sh")
    local = tasks.index(["export", "AWS_ENDPOINT_URL=http://127.0.0.1:15056"])
    aws_i = [
        i
        for i, t in enumerate(tasks)
        if t[0] != "printf" and any(w == "aws" or w.startswith("aws ") for w in t)
    ]
    assert aws_i and local < min(aws_i)


def _check_kiro_scripts(d):
    zip_sum = r"printf '%s  %s\\n' [0-9a-f]{64} \"\$\{zip\}/aws\.zip\" \| sha256sum -c -$"
    _check_download(d / "prepare.sh", zip_sum, r'"\$\{zip\}/aws\.zip"')
    _check_download(d / "install-kiro.sh", r"sha256sum -c tools\.sha256$", r'"\$\{file\}"')
    _check_kiro_shell_endpoints(d)
    demo = _sh(d / "demo.sh")
    words = [w for t in demo for w in t]
    demo_eps = [w for w in words if w.startswith("AWS_ENDPOINT_URL")]
    assert demo_eps and set(demo_eps) == {"AWS_ENDPOINT_URL=http://127.0.0.1:15056"}
    assert not any(w == "-P" or w.startswith(("--publish", "--endpoint-url")) for w in words)
    moto = [t for t in demo if t[:2] == ["docker", "run"] and "${moto}" in t]
    assert len(moto) == 1
    _check_moto_flags(moto[0])


def _run_pytest(args, cwd, env=None):
    cmd = [sys.executable, "-m", "pytest", "-c/dev/null", "--rootdir=.", "-pno:cacheprovider"]
    return subprocess.run(cmd + args, cwd=cwd, env=env, capture_output=True, text=True, check=False)


def _check_ssh_demo_containers(d):
    demo_raw = "\n".join(_lines(d / "demo.sh"))
    assert not re.search(r"\bnet=host\b|--net(?:work)?(?:=|\s+)host\b", demo_raw)
    runs = [
        t
        for t in _sh(d / "demo.sh")
        if any("docker" in w for w in t) and any(w in ("run", "create") for w in t)
    ]
    names = {w for t in runs for w in t}
    assert {"ssh-demo-server", "ssh-demo-laptop"} <= names
    opened = ("--publish", "--net=host", "--network=host")
    short_p = (
        lambda w: w.startswith("-") and not w.startswith("--") and ("p" in w[1:] or "P" in w[1:])
    )
    assert not any(w == "host" or w.startswith(opened) or short_p(w) for t in runs for w in t)


def test_falsify_dop_001_ssh_server_loopback_and_key_permissions():
    """Verify loopback sshd binding and ordered key-permission refusal and recovery."""
    d = DEMOS / "ssh-server"
    p = _sh(d / "prepare.sh")
    sshd = [t for t in p if any("sshd" in x and x != "/run/sshd" for x in t)]
    assert sshd == [["/usr/sbin/sshd", "-o", "ListenAddress=127.0.0.1"]]
    assert "sshd_config" not in "\n".join(_lines(d / "prepare.sh"))
    assert not any(
        Path(w).name in ("service", "systemctl", "invoke-rc.d") or "/etc/init.d/" in w
        for t in p
        for w in t
    )
    _check_ssh_demo_containers(d)
    assert _typed("ssh-server", "demo.sh", "client.sh") == _shown("ssh-server")
    assert _sha("ssh-server") == RECORDED["ssh-server"]
    dlines = _lines(d / "Dockerfile")
    assert not any(s.upper().startswith("EXPOSE") for s in dlines)
    assert 'CMD ["/usr/sbin/sshd", "-D", "-e"]' in dlines
    seq = ["chmod 644 ~/.ssh/id_ed25519", "ssh server true", "chmod 600 ~/.ssh/id_ed25519"]
    seq.append('ssh server "echo back in"')
    steps, blocks = _steps(d / "steps.toml"), _blocks(d / "commands.out")
    smap = {s.get("type"): (i, s.get("exit")) for i, s in enumerate(steps)}
    bmap = {c: (i, out) for i, (c, out) in enumerate(blocks)}
    _check_seq([str(s.get("type", "")) for s in steps], smap, seq)
    _check_seq([c for c, _ in blocks], bmap, seq)
    assert [smap[c][1] for c in seq] == [0, 255, 0, 0]
    ref = "\n".join(bmap["ssh server true"][1])
    assert "UNPROTECTED PRIVATE KEY FILE" in ref and "Permission denied" in ref
    assert bmap['ssh server "echo back in"'][1] == ["back in"]


def test_falsify_dop_002_kiro_aws_pins_data_and_local_endpoint():
    """Verify sha256 pins, orders.csv schema, loopback moto endpoint, and AWS outputs."""
    d = DEMOS / "kiro-aws"
    _check_kiro_inputs(d)
    moto = [t for t in _sh(d / "prepare.sh") if any("moto_server" in tok for tok in t)]
    assert moto
    for t in moto:
        _check_moto_flags(t)
    ep = "AWS_ENDPOINT_URL"
    eps = [t for t in _sh(d / "tasks.sh") if any(x == ep or x.startswith(ep + "=") for x in t)]
    assert eps and all(t == ["export", "AWS_ENDPOINT_URL=http://127.0.0.1:15056"] for t in eps)
    bmap = {c: (i, out) for i, (c, out) in enumerate(_blocks(d / "commands.out"))}
    ep_i = bmap["export AWS_ENDPOINT_URL=http://127.0.0.1:15056"][0]
    mb_i, mb_out = bmap["aws s3 mb s3://course-reports"]
    assert ep_i < mb_i and mb_out == ["make_bucket: course-reports"]
    assert bmap['aws s3 ls | cut -d" " -f3'][1] == ["course-reports"]
    assert bmap["aws dynamodb list-tables --output text"][1] == ["TABLENAMES\tmusic"]
    sc = "aws dynamodb scan --table-name music --query 'Items[].[artist.S, title.S]' --output text"
    assert bmap[sc][1] == ["Nina\tSinnerman"]
    _check_kiro_scripts(d)
    assert _typed("kiro-aws", "inside.sh", "tasks.sh") == _shown("kiro-aws")
    _cats("kiro-aws")
    assert _sha("kiro-aws") == RECORDED["kiro-aws"]


def test_falsify_dop_003_pytest_classes_coverage_and_old_name_fix(tmp_path):
    """Verify 100% line+branch coverage on test_classes.py and old_names.py failure/fix."""
    d = DEMOS / "pytest-classes"
    cov = ["--cov=test_classes", "--cov-branch", "--cov-fail-under=100", "test_classes.py"]
    res = _run_pytest(cov, cwd=d, env={**os.environ, "COVERAGE_FILE": str(tmp_path / ".coverage")})
    assert res.returncode == 0, res.stdout + res.stderr
    assert _typed("pytest-classes", "inside.sh") == _shown("pytest-classes")
    assert _sha("pytest-classes") == RECORDED["pytest-classes"]
    assert "3 passed" in res.stdout and "Total coverage: 100.00%" in res.stdout
    assert re.search(r"test_classes\.py\s+\d+\s+0\s+\d+\s+0\s+100%", res.stdout)
    old_src = (d / "old_names.py").read_text(encoding="utf-8")
    cls = [n for n in ast.parse(old_src).body if isinstance(n, ast.ClassDef)][0]
    methods = {n.name for n in cls.body if isinstance(n, ast.FunctionDef)}
    assert cls.name == "TestOldNames" and "setup" in methods and "setup_method" not in methods
    iso = tmp_path / "old_names.py"
    iso.write_text(old_src, encoding="utf-8")
    fail = _run_pytest(["-q", "old_names.py"], cwd=tmp_path)
    assert fail.returncode == 1 and "AttributeError" in fail.stdout
    iso.write_text(old_src.replace("def setup(self):", "def setup_method(self):"), encoding="utf-8")
    ok = _run_pytest(["-q", "old_names.py"], cwd=tmp_path)
    assert ok.returncode == 0 and "1 passed" in ok.stdout
