"""Falsifiers for contracts/demo-s3-lister-lambda-v1.yaml."""

import json, re, shutil, subprocess
from pathlib import Path

DEMO = Path(__file__).resolve().parent.parent / "demos" / "s3-lister-lambda"
read = lambda rel: (DEMO / rel).read_text(encoding="utf-8")


def test_falsify_s3l_001_greeting_and_unique_request_ids():
    """Part 1 exposes greeting formatting, unique request IDs, and passing Rust tests."""
    lib, out = read("src/lib.rs"), read("commands.out")
    syms = ("IncomingMessage", "OutgoingMessage", "handle_greeting", "request_ids_unique")
    ids = re.findall(r'"req_id":"([^"]+)"', out)
    assert all(s in lib for s in syms) and '"msg":"Command hi."' in out
    assert '"msg":"Hello hi."' in out and len(ids) == 3 and len(set(ids)) == 3
    if shutil.which("cargo"):
        subprocess.run(["cargo", "test", "--manifest-path", f"{DEMO}/Cargo.toml", "-q"], check=True)


def test_falsify_s3l_002_list_handler_and_not_async_step():
    """Part 2 exposes the bucket lister and preserves the non-async compile-error draft."""
    lib, draft, out = read("src/lib.rs"), read("steps/not-async.rs"), read("commands.out")
    syms = ("BucketLister", "handle_list_command", "format_bucket_count", "unknown command:")
    assert all(s in lib for s in syms) and 'exclude = ["new", "template"]' in read("Cargo.toml")
    assert "\nfn list_buckets(" in draft and "async fn list_buckets(" not in draft
    assert '{"buckets":["course-data","course-logs"]}' in out and "unknown command: delete" in out
    assert 'cargo test --manifest-path "${here}/Cargo.toml"' in read("demo.sh")


def test_falsify_s3l_003_least_privilege_policy():
    """Part 3 policy grants only s3:ListAllMyBuckets on * and forbids wildcard actions."""
    p = json.loads(read("policy.json"))
    want = [{"Effect": "Allow", "Action": "s3:ListAllMyBuckets", "Resource": "*"}]
    assert p["Version"] == "2012-10-17" and p["Statement"] == want
    assert "--release --arm64" in read("Makefile")
