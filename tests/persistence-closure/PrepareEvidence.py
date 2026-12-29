"""Validate 006.5 tool captures and preserve synthetic lease identity relationships."""
from __future__ import annotations
import argparse
import hashlib
import importlib.util
import json
from pathlib import Path
import re

FAMILIES = {"recovery": (50, 0), "controls": (36, 14), "historical-remediated": (24, 1),
            "historical-readiness": (7, 1), "existing25": (25, 0), "closure": (35, 0),
            "contract-persistence": (25, 0), "contract-readiness": (8, 0)}

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output_parent", type=Path)
    args = parser.parse_args()
    root = Path.cwd()
    spec = importlib.util.spec_from_file_location("evidence64", root / "tests/persistence-reliability/PrepareEvidence.py")
    previous = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(previous)
    names = ["baseline-persistence", "baseline-readiness"]
    names += [f"{family}-run{run}" for family in FAMILIES for run in (1, 2)]
    captures = {name: previous.read_capture(args.output_parent / "raw-evidence" / f"{name}.json") for name in names}
    assert (captures["baseline-persistence"]["passed"], captures["baseline-persistence"]["failed"]) == (23, 2)
    assert (captures["baseline-readiness"]["passed"], captures["baseline-readiness"]["failed"]) == (7, 1)
    total = 0
    rows = []
    for family, (passed, failed) in FAMILIES.items():
        first, second = [captures[f"{family}-run{run}"] for run in (1, 2)]
        for run in (first, second):
            assert (run["passed"], run["failed"], run["timeouts"]) == (passed, failed, 0)
            assert all(" cleanup " not in case.get("message", "") for case in run["cases"])
            total += run["run"]
        assert [(c["name"], c["status"]) for c in first["cases"]] == [(c["name"], c["status"]) for c in second["cases"]]
        rows.append(f"\n### {family}\n\n| Case | Run 1 | Run 2 |\n| --- | --- | --- |")
        rows += [f"| {a['name']} | {a['status'].upper()} | {b['status'].upper()} |" for a, b in zip(first["cases"], second["cases"])]
        print(f"{family} repeated identically with {passed}/{passed + failed} passes")
    assert total == 452
    old = json.loads((root / "docs/evidence/assignment0064-persistence-run1.json").read_text())
    assert [(c["name"], c["status"]) for c in old["cases"]] == [(c["name"], c["status"]) for c in captures["controls-run1"]["cases"]]
    aliases = {}
    for value in captures.values():
        for token in re.findall(r'"(?:Token|LeaseToken)"\s*:\s*"([0-9a-fA-F-]{36})"', json.dumps(value)):
            aliases.setdefault(token, f"TEST_LEASE_{len(aliases) + 1:04d}")
    for name, value in captures.items():
        text = json.dumps(value, indent=2)
        for token, alias in aliases.items():
            text = text.replace(token, alias)
        (root / "docs/evidence" / f"assignment0065-{name}.json").write_text(text + "\n", encoding="utf-8")
    (args.output_parent / "synthetic-lease-aliases.json").write_text(json.dumps(aliases, indent=2), encoding="utf-8")
    manifest = json.loads((args.output_parent / "final-verified/reliability-manifest.json").read_text(encoding="utf-8-sig"))
    for entry in manifest["files"]:
        assert hashlib.sha256(Path(entry["path"]).read_bytes()).hexdigest().upper() == entry["sha256"], entry
    (root / "docs/evidence/assignment0065-runtime-inputs.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    (args.output_parent / "result-tables.md").write_text("\n".join(rows) + "\n", encoding="utf-8")
    print(f"Validated {len(captures)} captures and {total} final executions with {len(aliases)} consistent synthetic lease aliases")

if __name__ == "__main__":
    main()
