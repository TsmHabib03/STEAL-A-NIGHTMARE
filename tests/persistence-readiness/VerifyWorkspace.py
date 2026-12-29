"""Verify 006.6 evidence and preservation without contacting a persistence backend."""
from __future__ import annotations

import argparse
import ast
from datetime import datetime, timezone
import hashlib
import json
from pathlib import Path
import re
import subprocess
from urllib.parse import unquote


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("output_parent", type=Path)
    parser.add_argument("--rebuild", type=Path)
    args = parser.parse_args()
    root = Path.cwd()

    def read(path: Path) -> object:
        return json.loads(path.read_text(encoding="utf-8-sig"))

    def sha(path: Path) -> str:
        return hashlib.sha256(path.read_bytes()).hexdigest().upper()

    baseline = read(root / "docs/evidence/assignment0066-baseline.json")
    for name in ("IncomeJournal.lua", "ReceiptMigration.lua", "MockPersistence.lua"):
        assert sha(root / "Assignment006-Isolated/Closure0065/src/server" / name) == sha(
            root / "Assignment006-Isolated/Readiness0066/src/server" / name)
    report = (root / "docs/ASSIGNMENT_006_6_PERSISTENCE_PRODUCTION_READINESS.md").read_text(encoding="utf-8")
    protected = re.findall(r"^\| ([^|]+) \| `([A-F0-9]{64})` \|$", report, re.MULTILINE)
    assert len(protected) == 6
    for path, digest in protected:
        assert sha(root / path) == digest, path
    allowed = {"README.md", "docs/DECISION_LOG.md"}
    records = []
    for entry in baseline["files"]:
        path = root / entry["path"]
        actual = sha(path) if path.exists() else None
        changed = actual != entry["sha256"]
        assert not changed or entry["path"] in allowed, (entry, actual)
        records.append(dict(entry, currentSha256=actual, matchesBaseline=not changed,
                            classification="assignment-documentation" if changed else "preserved"))
    assert len(records) == len(baseline["files"])
    assert sum(not row["matchesBaseline"] for row in records) == 2

    concurrent = []
    for entry in baseline["concurrent"]:
        current = sha(root / entry["path"])
        concurrent.append(dict(entry, currentSha256=current,
                               matchesBaseline=current == entry["sha256"],
                               excludedFromAssignment=True))

    manifest = read(root / "docs/evidence/assignment0066-runtime-inputs.json")
    tested = []
    generated = []
    composition = (args.output_parent / "final-verified").resolve()
    for entry in manifest["files"]:
        path = Path(entry["path"])
        actual = sha(path)
        assert actual == entry["sha256"], entry
        tested.append(dict(entry, currentSha256=actual, matchesTested=True))
        if args.rebuild and path.is_relative_to(composition) and path.suffix == ".lua":
            other = args.rebuild.resolve() / path.relative_to(composition)
            assert sha(other) == actual, (path, other)
            generated.append(dict(relative=str(path.relative_to(composition)), sha256=actual))
    assert tested
    if args.rebuild:
        assert generated

    expected = {"recovery": (50, 0), "controls": (36, 14), "historical-remediated": (24, 1),
                "historical-readiness": (7, 1), "existing25": (25, 0), "closure": (35, 0),
                "contract-persistence": (25, 0), "contract-readiness": (8, 0), "production": (33, 0)}
    suites = []
    for family, (passed, failed) in expected.items():
        runs = [read(root / f"docs/evidence/assignment0066-{family}-run{n}.json") for n in (1, 2)]
        assert [(case["name"], case["status"]) for case in runs[0]["cases"]] == [
            (case["name"], case["status"]) for case in runs[1]["cases"]]
        for number, run in enumerate(runs, 1):
            assert run["status"] == "Complete" and run["timeouts"] == 0
            assert run["passed"] == passed and run["failed"] == failed
            assert len(run["cases"]) == passed + failed
            assert sum(case["status"] == "pass" for case in run["cases"]) == passed
            assert all(" cleanup " not in case.get("message", "") for case in run["cases"])
            suites.append(dict(family=family, run=number, passed=passed, failed=failed, timeouts=0))
    assert sum(row["passed"] + row["failed"] for row in suites) == 518
    assert read(args.output_parent / "gitleaks.json") == []
    assert "Ran 6 tests" in (args.output_parent / "inspector-tests.txt").read_text()
    assert "OK" in (args.output_parent / "inspector-tests.txt").read_text()
    assert (args.output_parent / "root-final.rbxlx").stat().st_size > 0
    assert (args.output_parent / "rebuild/Harness.rbxl").stat().st_size > 0

    links = []
    documents = [root / "README.md", root / "docs/DECISION_LOG.md",
                 root / "docs/ASSIGNMENT_006_6_PERSISTENCE_PRODUCTION_READINESS.md",
                 root / "Assignment006-Isolated/Readiness0066/SCHEDULING_CONTRACT.md",
                 root / "tests/persistence-readiness/README.md"]
    output = root / "docs/evidence/assignment0066-verification.json"
    for path in documents:
        for target in re.findall(r"\]\(([^)]+)\)", path.read_text(encoding="utf-8")):
            if "://" in target or target.startswith("#"):
                continue
            linked = (path.parent / unquote(target.split("#")[0])).resolve()
            assert linked == output.resolve() or linked.exists(), (path, target)
            links.append(dict(document=str(path.relative_to(root)), target=target))
    evidence = list((root / "docs/evidence").glob("assignment0066-*.json"))
    for path in evidence:
        read(path)
    for path in (root / "tests/persistence-readiness").glob("*.py"):
        ast.parse(path.read_text(encoding="utf-8"))
    subprocess.run(["git", "diff", "--check"], check=True)
    assert (root / "scratch/assignment0071").is_dir()
    fullmap = root / "Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl"
    assert sha(fullmap) == sha(args.output_parent / "Idle-Verification.rbxl")

    source_paths = list((root / "Assignment006-Isolated/Readiness0066").rglob("*"))
    source_paths += list((root / "tests/persistence-readiness").rglob("*"))
    scoped = [dict(path=str(path.relative_to(root)), sha256=sha(path)) for path in source_paths
              if path.is_file() and "__pycache__" not in path.parts]
    result = dict(verifiedAtUtc=datetime.now(timezone.utc).isoformat(), verdict="BLOCKED",
                  initialHead=baseline["head"], branch="main", baselineFiles=records,
                  comparison=dict(total=len(records), preserved=len(records)-2, assignmentDocumentationChanges=2),
                  concurrentExcluded=concurrent, testedInputs=tested, scopedFiles=scoped,
                  regeneratedLuaFiles=generated, suites=suites,
                  checks=dict(rootRojoBuild="PASS", finalHarnessBuild="PASS",
                              inspectorUnitTests="6/6 PASS with existing local dependencies",
                              secretScan="PASS with existing gitleaks configuration, no findings",
                              whitespace="PASS", jsonFiles=len(evidence), documentationLinks=len(links),
                              disposableFullmapMatchesProtected=True, priorIgnoredScratchRetained=True),
                  boundary="Disk preservation and local deterministic contracts. No real DataStore or unsaved Studio-state verification.")
    output.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(dict(comparison=result["comparison"], checks=result["checks"], suites=suites), indent=2))


if __name__ == "__main__":
    main()
