"""Validate fresh 006.11 captures and retain every acceptance failure."""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import re

BASELINE = {
    "recovery": (50, 0), "controls": (36, 14), "historical-remediated": (24, 1),
    "historical-readiness": (7, 1), "existing25": (25, 0), "closure": (35, 0),
    "contract-persistence": (25, 0), "contract-readiness": (8, 0), "production": (33, 0),
    "accounting": (2, 14), "root-review": (1, 7), "recovery-gate": (6, 6),
}
FINAL = dict(BASELINE, recovery=(49, 1), controls=(42, 8), accounting=(16, 0),
             **{"root-review": (2, 6), "recovery-gate": (8, 4)})


def array(value):
    """Studio transport can encode a dense array as numeric object properties."""
    if isinstance(value, list):
        return value
    assert isinstance(value, dict) and value, "expected an array or nonempty numeric object"
    keys = sorted(value, key=int)
    assert keys == [str(i) for i in range(1, len(keys) + 1)], "noncontiguous array"
    return [value[key] for key in keys]


def read_capture(path):
    pages = json.loads(path.read_text(encoding="utf-8-sig"))
    summary, cases = None, []
    for page in pages:
        assert not page.get("isError"), f"tool failure in {path}"
        texts = [c["text"] for c in page["content"] if c["type"] == "text"]
        assert len(texts) == 1
        result = json.loads(texts[0])
        assert result["status"] == "Complete", "incomplete capture"
        if summary is None:
            summary = {k: v for k, v in result.items() if k != "cases"}
        assert all(result[k] == summary[k] for k in ("status", "run", "passed", "failed", "timeouts"))
        cases.extend(array(result["cases"]))
    assert summary and len(cases) == summary["run"] == summary["passed"] + summary["failed"]
    assert len({c["name"] for c in cases}) == len(cases), "duplicate or missing page"
    assert sum(c["status"] == "pass" for c in cases) == summary["passed"]
    assert sum(c["status"] == "timeout" for c in cases) == summary["timeouts"]
    return dict(**summary, cases=cases, rawSha256=hashlib.sha256(path.read_bytes()).hexdigest().upper())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output_parent", type=Path)
    args = parser.parse_args()
    root = Path.cwd()
    captures, tables, comparisons = {}, [], []
    for phase, expected in (("baseline", BASELINE), ("final", FINAL)):
        for family, totals in expected.items():
            names = [f"{phase}-{family}-run{n}" for n in (1, 2)]
            runs = [read_capture(args.output_parent / "raw-evidence" / f"{name}.json") for name in names]
            for name, run in zip(names, runs):
                assert (run["passed"], run["failed"]) == totals, name
                assert run["timeouts"] == 0, name
                captures[name] = run
            assert [(c["name"], c["status"]) for c in runs[0]["cases"]] == [
                (c["name"], c["status"]) for c in runs[1]["cases"]], names
    for family in BASELINE:
        before, after = [captures[f"{phase}-{family}-run1"] for phase in ("baseline", "final")]
        assert [c["name"] for c in before["cases"]] == [c["name"] for c in after["cases"]]
        tables += [f"\n## {family}\n", "| Case | Before, both runs | After, both runs |",
                   "| --- | --- | --- |"]
        for a, b in zip(before["cases"], after["cases"]):
            tables.append(f"| {a['name']} | {a['status'].upper()} | {b['status'].upper()} |")
            if a["status"] != b["status"]:
                comparisons.append(dict(family=family, name=a["name"], before=a["status"], after=b["status"]))
    regressions = [c for c in comparisons if c["before"] == "pass"]
    assert len(regressions) == 1 and regressions[0]["name"] == "Control reproduces production debit refund"
    assert sum(r["run"] for r in captures.values()) == 1180
    aliases = {}
    for value in captures.values():
        for token in re.findall(r'"(?:Token|LeaseToken)"\s*:\s*"([0-9a-fA-F-]{36})"', json.dumps(value)):
            aliases.setdefault(token, f"TEST_LEASE_{len(aliases) + 1:04d}")
    target = root / "docs/evidence/assignment00611"
    target.mkdir(exist_ok=True)
    for name, value in captures.items():
        content = json.dumps(value, indent=2)
        for token, alias in aliases.items():
            content = content.replace(token, alias)
        (target / f"{name}.json").write_text(content + "\n", encoding="utf-8")
    (args.output_parent / "synthetic-lease-aliases.json").write_text(json.dumps(aliases, indent=2), encoding="utf-8")
    summary = dict(captures=len(captures), executions=1180, unexpectedRunnerTimeouts=0,
                   beforePerRun=dict(cases=295, passed=252, failed=43),
                   afterPerRun=dict(cases=295, passed=274, failed=21), changes=comparisons,
                   note="All failures retained. The refund negative control changes to FAIL because the debit is corrected.")
    (target / "summary.json").write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8")
    (target / "CASE_RESULTS.md").write_text("# Assignment 006.11 case results\n\n"
        "Each before and after column represents two matching fresh Play runs. Full diagnostics are in the adjacent JSON captures.\n"
        + "\n".join(tables) + "\n", encoding="utf-8")
    print(json.dumps(summary, indent=2))


if __name__ == "__main__":
    main()
