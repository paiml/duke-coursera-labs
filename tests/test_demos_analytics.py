"""Falsifiers of contracts/demos-analytics-v1.yaml for Python and Spark demos."""

import ast, csv, json, logging, re, runpy, sqlite3, sys
from datetime import datetime
from pathlib import Path
from types import SimpleNamespace as NS

import pandas as pd, pyarrow as pa, pytest, yaml

from test_demos_ops_pytest import _cats, _sha, _shown, _typed

DEMOS = Path(__file__).resolve().parent.parent / "demos"
_read = lambda rel: (DEMOS / rel).read_text("utf-8")
_yml = lambda rel: yaml.safe_load(_read(rel))
_run = lambda rel: runpy.run_path(str(DEMOS / rel))
_stub = lambda mp, **m: [mp.setitem(sys.modules, k.replace("_", "."), v) for k, v in m.items()]

# sha256 of what a real `sh demo.sh` printed (30 Dec 2026); none of these demos has a line that is left out.
# A new value comes from a new real run.
RECORDED = {
    "pandas-update": "c1b2a876989228fe482f6f9c74c817aecb1d3cb5a53251ec5b2e7e2c51c6a95b",
    "delta-reliable": "f029c7e290bdccecff9c5d183a5275fb7ab51d9a1bf4f83eb185bdadc931b5bd",
    "azure-ai-ml": "d5c0f4246e843bd91e6813ffe50adfcdfbc966a09e3918c2fff518d41243ffdf",
    "spark-pipeline": "fcb3ee0a6fb92dd72760f388cb6a363167ec00165ff83bcaab5a6074590d3369",
}


def _block(demo, cmd):
    """The lines that commands.out shows under `$ cmd`."""
    after = _read(f"{demo}/commands.out").split(f"$ {cmd}\n", 1)[1]
    return re.split(r"^\$ ", after, flags=re.M)[0].rstrip("\n").splitlines()


def test_falsify_anl_001_pandas_update_cow_and_transcript(monkeypatch, capsys):
    """run.py executes steps.py under Copy-on-Write and blocks chained mutation."""
    steps = _read("pandas-update/steps.py").splitlines()
    shown = _read("pandas-update/commands.out").splitlines()
    assert ast.parse("\n".join(steps)) and [s[4:] for s in shown if s.startswith(">>> ")] == steps
    monkeypatch.chdir(DEMOS / "pandas-update")
    with pd.option_context("mode.copy_on_write", True):
        with pytest.warns(Warning, match="chained"):
            _run("pandas-update/run.py")
        out = capsys.readouterr().out.splitlines()
        with pytest.warns(Warning, match="chained"):
            ns = _run("pandas-update/steps.py")
    assert out[out.index('>>> hasattr(clients, "append")') + 1] == "False"
    assert ">>> clients.reset_index()" in out
    assert out[out.index('>>> clients["visits"].tolist()') + 1] == "[10, 10, 2, 7]"
    assert out[-2:] == ['>>> clients["visits"].tolist()', "[7, 7, 0, 4]"]
    assert ns["clients"]["visits"].tolist() == [7, 7, 0, 4] and shown[-1] == "[7, 7, 0, 4]"
    # run.py under the pandas of the tests prints what the run of the demo printed, but for the warning's text,
    # which comes from pandas and reaches the test as a warning, not as output
    block = _block("pandas-update", "python run.py")
    warned = block.index(">>> " + steps[-2]) + 1
    assert block[warned].startswith("<console>:1: ChainedAssignmentError: ")
    assert out == block[:warned] + block[block.index(">>> " + steps[-1], warned) :]
    assert _typed("pandas-update", "inside.sh") == _shown("pandas-update")
    pin = re.search(r"pandas==([\d.]+)", _shown("pandas-update")[0]).group(1)
    assert _block("pandas-update", _shown("pandas-update")[1]) == [f"pandas {pin}"]
    assert _sha("pandas-update") == RECORDED["pandas-update"]


class _Delta:
    """A table that keeps every version in memory, for a demo that imports deltalake."""

    def __init__(self, root):
        self.versions, self.history, self.checks = [], [], {}
        self.con, self.log = sqlite3.connect(":memory:"), root / "sales/_delta_log"
        self.log.mkdir(parents=True)
        (self.log / "00000000000000000000.crc").write_text("{}", "utf-8")

    def holds(self, sql, row):
        query = f"SELECT ({sql}) FROM (SELECT ? id,? amount)"
        return self.con.execute(query, row).fetchone()[0]

    def commit(self, op, tbl):
        rows = list(zip(tbl["id"].to_pylist(), tbl["amount"].to_pylist()))
        for sql in self.checks.values():
            if not all(self.holds(sql, row) for row in rows):
                raise ValueError(sql)
        (self.log / f"{len(self.history):020d}.json").write_text("{}", "utf-8")
        self.versions.append(tbl)
        self.history.append({"version": len(self.history), "operation": op})

    def write(self, path, tbl, mode="error"):
        assert path == "sales" and mode in ("error", "append")
        if mode == "error" and self.versions:
            raise FileExistsError("Table already exists")
        if not pa.types.is_int64(tbl["amount"].type):
            raise TypeError("Cast error: Cannot cast string to Int64")
        whole = pa.concat_tables([self.versions[-1], tbl]) if mode == "append" else tbl
        self.commit("WRITE", whole)

    def add_constraint(self, check):
        self.checks.update(check)
        self.commit("ADD CONSTRAINT", self.versions[-1])

    def table(self, path, version=None):
        assert path == "sales"
        v = len(self.versions) - 1 if version is None else version
        t = lambda engine=None: self.versions[v] if engine == "datafusion" else None
        h = lambda: list(reversed(self.history))
        alter = NS(add_constraint=self.add_constraint)
        return NS(alter=alter, version=lambda: v, to_pyarrow_table=t, history=h)


def test_falsify_anl_002_delta_reliable_checks_and_time_travel(tmp_path, monkeypatch, capsys):
    """demo.py refuses invalid writes, logs three commits, and reads version 0."""
    fake = _Delta(tmp_path)
    lake = NS(DeltaTable=fake.table, __version__="1.7.0", write_deltalake=fake.write)
    _stub(monkeypatch, deltalake=lake)
    monkeypatch.chdir(tmp_path)
    ns, lines = _run("delta-reliable/demo.py"), capsys.readouterr().out.splitlines()
    assert fake.checks == {"positive": "amount > 0"}
    assert sum(s.startswith("refused:") for s in lines) == 2
    assert any("Cast error" in s for s in lines) and any("amount > 0" in s for s in lines)
    assert not fake.holds("amount > 0", (9, 0)) and not fake.holds("amount > 0", (9, -1))
    assert "table.history()\n0 WRITE\n1 WRITE\n2 ADD CONSTRAINT" in "\n".join(lines)
    assert "2 3" in lines and "{'id': [1, 2], 'amount': [30, 45]}" in lines
    assert lines[-3:] == [f"{i:020d}.json" for i in range(3)]
    with pytest.raises(SystemExit, match="must be refused"):
        ns["refused"](lambda: None)
    # the same program prints the transcript; only the wording of a refusal is deltalake's own
    cut = lambda out: ["refused:" if s.startswith("refused: ") else s for s in out]
    assert cut(lines) == cut(_block("delta-reliable", "python demo.py"))
    assert _typed("delta-reliable", "inside.sh") == _shown("delta-reliable")
    assert _sha("delta-reliable") == RECORDED["delta-reliable"]


def _azure_download(tmp_path, monkeypatch, capsys, path):
    """load_holidays.py asks the storage of data.yml; name, size and date of the file are those of the run."""
    cont, account, prefix = re.match(
        r"wasbs://(\w+)@(\w+)\.blob\.core\.windows\.net/(.+)", path
    ).groups()
    block = _block("azure-ai-ml", "python load_holidays.py")
    name, size, day = (s.split(": ", 1)[1] for s in block)
    assert name.startswith(prefix)
    blob = NS(name=name, size=int(size.split()[0]), last_modified=datetime.fromisoformat(day))

    other = NS(name=f"{prefix}_SUCCESS", size=0, last_modified=datetime.fromisoformat(day))

    def container(url, asked):
        assert (url, asked) == (f"https://{account}.blob.core.windows.net", cont)
        found = lambda name_starts_with: [other, blob] if name_starts_with == prefix else []
        dl = lambda n: NS(readall=lambda: b"PAR1" if n == name else b"BAD")
        return NS(list_blobs=found, download_blob=dl)

    _stub(monkeypatch, azure_storage=NS(), azure_storage_blob=NS(ContainerClient=container))
    monkeypatch.chdir(tmp_path)
    _run("azure-ai-ml/load_holidays.py")
    assert capsys.readouterr().out.splitlines() == block
    assert (tmp_path / "data" / "holidays.parquet").read_bytes() == b"PAR1"


def _azure_check(tmp_path, monkeypatch, capsys):
    """check.py against a loader that refuses a field no job has."""

    class Refused(Exception):
        pass

    def load_kind(want_type, fields):
        def _load(name):
            spec = yaml.safe_load(Path(name).read_text(encoding="utf-8"))
            assert spec["type"] == want_type, name
            for field in set(spec) - set(fields):
                raise Refused(json.dumps({"errors": json.dumps({field: ["Unknown field."]})}))
            compute = spec.get("compute", "").replace("azureml:", "")
            return NS(type=spec["type"], compute=compute, name=spec.get("name"))

        return _load

    for name in ("job.yml", "data.yml"):
        (tmp_path / name).write_text(_read("azure-ai-ml/" + name), encoding="utf-8")
    job_fields = "$schema type code command inputs environment compute".split()
    data_fields = "$schema type name path".split()
    ml = NS(
        load_job=load_kind("command", job_fields), load_data=load_kind("uri_folder", data_fields)
    )
    _stub(monkeypatch, azure_ai_ml=ml)
    _stub(monkeypatch, marshmallow=NS(ValidationError=Refused))
    monkeypatch.chdir(tmp_path)
    try:
        _run("azure-ai-ml/check.py")
    finally:
        logging.disable(logging.NOTSET)
    assert capsys.readouterr().out.splitlines() == _block("azure-ai-ml", "python check.py")


def _azure_connect(monkeypatch, capsys, cfg):
    cred = object()
    client = NS(workspace_name=cfg["workspace_name"], resource_group_name=cfg["resource_group"])

    def from_config(credential):
        assert credential is cred
        return client

    ml = NS(MLClient=NS(from_config=from_config))
    _stub(monkeypatch, azure_ai_ml=ml, azure_identity=NS(DefaultAzureCredential=lambda: cred))
    monkeypatch.chdir(DEMOS / "azure-ai-ml")
    _run("azure-ai-ml/connect.py")
    block = _block("azure-ai-ml", "python connect.py")
    assert block[0] == "Found the config file in: ./config.json"  # printed by the library
    assert capsys.readouterr().out.splitlines() == block[1:]


def test_falsify_anl_003_azure_ml_specs_and_count(tmp_path, monkeypatch, capsys):
    """Azure ML manifests match build.py and src/count.py filters SE 2030 holidays."""
    az = "azure-ai-ml/"
    cfg, d, j = json.loads(_read(az + "config.json")), _yml(az + "data.yml"), _yml(az + "job.yml")
    assert cfg["subscription_id"] == "0" * 8 + "-0000-0000-0000-" + "0" * 12
    assert (cfg["resource_group"], cfg["workspace_name"]) == ("my-group", "my-workspace")
    assert (d["name"], d["type"], j["type"]) == ("public-holidays", "uri_folder", "command")
    assert j["inputs"]["holidays"] == {"type": "uri_folder", "path": d["path"]}
    assert (DEMOS / az / j["code"] / "count.py").is_file() and ast.parse(_read(az + "check.py"))
    pins = [s for s in _read(az + "old-versions.txt").splitlines() if s and s[0] != "#"]
    assert all("==" in pin for pin in pins) and "pandas==2.0.0" in pins
    consts = NS(AssetTypes=NS(URI_FOLDER="uri_folder", CUSTOM_MODEL="custom_model"))
    _stub(monkeypatch, azure=NS(), azure_ai=NS(), azure_ai_ml=NS(Input=NS, command=NS))
    _stub(monkeypatch, azure_ai_ml_constants=consts, azure_ai_ml_entities=NS(Model=NS))
    job, bout = _run(az + "build.py")["job"], capsys.readouterr().out
    assert (job.code, job.command, job.environment) == (j["code"], j["command"], j["environment"])
    assert f"azureml:{job.compute}" == j["compute"] == "azureml:cpu-cluster"
    assert job.inputs["holidays"] == NS(type=j["inputs"]["holidays"]["type"], path="data")
    assert f"job command: {j['command']}" in bout and "holiday-model custom_model" in bout
    assert bout.splitlines() == _block("azure-ai-ml", "python build.py")
    dts = pd.to_datetime(
        [f"2030-01-{x}" for x in (1, 6, 13, 20)]
        + ["2029-12-25", "2031-01-01", "2030-07-04", "2030-05-17"]
    )
    cols = "countryOrRegion holidayName countryRegionCode date".split()
    rows = zip(
        ["Sweden"] * 6 + ["US", "Norway"],
        "H1 H2 H3 H4 OldSE NextSE July4 ConstDay".split(),
        ["SE"] * 6 + ["US", "NO"],
        dts,
    )
    pd.DataFrame(rows, columns=cols).to_parquet(tmp_path / "h.parquet", index=False)
    monkeypatch.setattr(sys, "argv", ["count.py", "--data", str(tmp_path / "h.parquet")])
    out = (_run(az + "src/count.py"), capsys.readouterr().out)[1]
    assert "rows: 8\n" in out and "countries: 3\n" in out and "Sweden in 2030: 4\n" in out
    assert "H1" in out and "H3" in out
    assert all(x not in out for x in ("H4", "OldSE", "NextSE", "July4", "ConstDay"))
    _azure_download(tmp_path, monkeypatch, capsys, d["path"])
    _azure_check(tmp_path, monkeypatch, capsys)
    _azure_connect(monkeypatch, capsys, cfg)
    # submit.py needs a workspace and is never run; only the files it names are read
    nodes = ast.walk(ast.parse(_read(az + "submit.py")))
    calls = [n for n in nodes if isinstance(n, ast.Call) and isinstance(n.func, ast.Name)]
    loaded = {c.func.id: c.args[0].value for c in calls if c.func.id.startswith("load_")}
    assert loaded == {"load_data": "data.yml", "load_job": "job.yml"}
    needs = _read(az + "requirements.txt").split()
    ver = _block("azure-ai-ml", "python -c 'import azure.ai.ml; print(azure.ai.ml.__version__)'")
    assert all("==" in n for n in needs) and f"azure-ai-ml=={ver[0]}" in needs
    assert _typed("azure-ai-ml", "inside.sh") == _shown("azure-ai-ml")
    _cats("azure-ai-ml")
    assert _sha("azure-ai-ml") == RECORDED["azure-ai-ml"]


def test_falsify_anl_004_spark_pipeline_filter_and_sql(monkeypatch):
    """Spark pipeline filters non-positive rows and SQL matches commands.out."""
    sp = "spark-pipeline/"
    spec, dpy = _yml(sp + "spark-pipeline.yml"), sp + "transformations/diamonds.py"
    assert spec["libraries"][0]["glob"]["include"] == "transformations/**"
    tdir = DEMOS / sp / spec["libraries"][0]["glob"]["include"].split("/")[0]
    files = sorted(p.name for p in tdir.rglob("*") if p.is_file())
    assert spec["name"] == "diamonds" and files == ["diamonds.py", "price_by_cut.sql"]
    exp, mv = ["diamonds_raw", "diamonds_clean"], "materialized_view"
    fns = [n for n in ast.parse(_read(dpy)).body if isinstance(n, ast.FunctionDef)]
    assert [(n.name, n.decorator_list[0].attr) for n in fns] == [(v, mv) for v in exp]
    calls, views = [], []
    w = lambda n: NS(where=lambda p: (calls.append(("where", n, p)), "clean_df")[1])
    rdr = NS(csv=lambda p, **k: (calls.append(("csv", p, k)), "raw_df")[1], table=w)
    dp = NS(materialized_view=lambda fn: (views.append(fn.__name__), fn)[1])
    sql = NS(SparkSession=NS(active=lambda: NS(read=rdr)))
    _stub(monkeypatch, pyspark=NS(pipelines=dp, sql=sql), pyspark_pipelines=dp, pyspark_sql=sql)
    ns = _run(dpy)
    assert views == exp and [ns[v]() for v in views] == ["raw_df", "clean_df"]
    assert calls[0] == ("csv", "diamonds.csv", {"header": True, "inferSchema": True})
    assert calls[1][:2] == ("where", "diamonds_raw")
    con, pred = sqlite3.connect(":memory:"), calls[1][2]
    probe = [
        (0.5, "G", 0),
        (0.0, "G", 500),
        (0.0, "G", 0),
        (-0.5, "G", 500),
        (0.5, "G", -10),
        (0.5, "G", 500),
    ]
    q = f"SELECT 1 FROM (SELECT ? carat,? cut,? price) WHERE {pred}"
    assert [r for r in probe if con.execute(q, r).fetchone()] == [(0.5, "G", 500)]
    con.execute("CREATE TABLE diamonds_raw (carat REAL, cut TEXT, price REAL)")
    with (DEMOS / sp / "diamonds.csv").open(encoding="utf-8") as fh:
        con.executemany("INSERT INTO diamonds_raw VALUES (:carat,:cut,:price)", csv.DictReader(fh))
    assert con.execute(f"SELECT count(*) FROM diamonds_raw WHERE NOT ({pred})").fetchone()[0] == 1
    con.execute(f"CREATE VIEW diamonds_clean AS SELECT * FROM diamonds_raw WHERE {pred}")
    vsql = _read(sp + "transformations/price_by_cut.sql")
    assert "CREATE MATERIALIZED VIEW" in vsql and con.execute(vsql.replace("MATERIALIZED ", "", 1))
    rows = _read(sp + "commands.out").split("cut\tdiamonds\taverage_price\n")[1].splitlines()
    assert [f"{c}\t{n}\t{a}" for c, n, a in con.execute(_read(sp + "query.sql"))] == rows
    assert _typed("spark-pipeline", "run.sh") == _shown("spark-pipeline")
    assert _sha("spark-pipeline") == RECORDED["spark-pipeline"]
