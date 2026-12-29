"""Validate recorded tool captures and publish identity-preserving local evidence.

Run from the repository root with the generated output parent as the argument.
Only test lease GUIDs in the captured responses are aliased. Original bytes stay
in ignored scratch. Assertions never infer a pass from missing records.
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import re


def read_capture(path: Path) -> dict:
    pages = json.loads(path.read_text(encoding="utf-8-sig"))
    records = []
    summary = None
    for page in pages:
        assert not page.get("isError"), f"Tool error in {path}"
        texts = [item["text"] for item in page["content"] if item["type"] == "text"]
        assert len(texts) == 1
        value = json.loads(texts[0])
        assert value["status"] == "Complete"
        if summary is None:
            summary = {key: item for key, item in value.items() if key != "cases"}
        assert all(value[key] == summary[key] for key in ("status", "run", "passed", "failed", "timeouts"))
        records.extend(value["cases"])
    assert summary is not None
    assert len(records) == summary["run"] == summary["passed"] + summary["failed"]
    assert len({item["name"] for item in records}) == len(records)
    assert sum(item["status"] == "pass" for item in records) == summary["passed"]
    assert sum(item["status"] == "timeout" for item in records) == summary["timeouts"]
    return dict(**summary, cases=records, rawSha256=hashlib.sha256(path.read_bytes()).hexdigest().upper())


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output_parent", type=Path)
    parser.add_argument("--composition", default="final-drained")
    args = parser.parse_args()
    root = Path.cwd()
    raw = args.output_parent / "raw-evidence"
    names = ["baseline-persistence", "baseline-readiness"]
    families = {"recovery": 50, "persistence": 50, "readiness": 8,
                "remediated-persistence": 25, "targeted": 25}
    names += [f"{family}-run{run}" for family in families for run in (1, 2)]
    captures = {name: read_capture(raw / f"{name}.json") for name in names}
    for family, count in families.items():
        first, second = (captures[f"{family}-run{run}"] for run in (1, 2))
        assert first["run"] == second["run"] == count
        assert first["timeouts"] == second["timeouts"] == 0
        assert [(c["name"], c["status"]) for c in first["cases"]] == [
            (c["name"], c["status"]) for c in second["cases"]]
        print(f"{family} repeated identically with {first['passed']}/{count} passes")
    for name in ("persistence", "readiness"):
        before, after = captures[f"baseline-{name}"], captures[f"{name}-run1"]
        if name == "persistence":
            assert [(c["name"], c["status"]) for c in before["cases"]] == [
                (c["name"], c["status"]) for c in after["cases"]]
    aliases = {}
    for value in captures.values():
        for token in re.findall(r'"(?:Token|LeaseToken)"\s*:\s*"([0-9a-fA-F-]{36})"', json.dumps(value)):
            aliases.setdefault(token, f"test-lease-{len(aliases) + 1:04d}")
    for name, value in captures.items():
        content = json.dumps(value, indent=2)
        for token, alias in aliases.items():
            content = content.replace(token, alias)
        (root / "docs/evidence" / f"assignment0064-{name}.json").write_text(content + "\n", encoding="utf-8")
    (args.output_parent / "synthetic-lease-aliases.json").write_text(json.dumps(aliases, indent=2), encoding="utf-8")
    manifest_path = args.output_parent / args.composition / "reliability-manifest.json"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8-sig"))
    for entry in manifest["files"]:
        assert hashlib.sha256(Path(entry["path"]).read_bytes()).hexdigest().upper() == entry["sha256"]
    (root / "docs/evidence/assignment0064-runtime-inputs.json").write_text(
        json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    rows = []
    for family in families:
        value = captures[f"{family}-run1"]
        rows.append(f"\n### {family}\n\n| Case | Run 1 | Run 2 |\n| --- | --- | --- |")
        rows += [f"| {case['name']} | {case['status'].upper()} | {case['status'].upper()} |" for case in value["cases"]]
    (args.output_parent / "result-tables.md").write_text("\n".join(rows) + "\n", encoding="utf-8")
    print(f"Validated {len(captures)} captures with {len(aliases)} consistently aliased synthetic lease identities")


if __name__ == "__main__":
    main()
