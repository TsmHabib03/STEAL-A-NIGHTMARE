"""Validate complete captures, retain failures and separate repeats from coverage."""
import argparse
import hashlib
import importlib.util
import json
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("audit_evidence", ROOT / "tests/persistence-audit/PrepareEvidence.py")
audit = importlib.util.module_from_spec(spec)
spec.loader.exec_module(audit)
FINAL = {"recovery": 50, "accounting": 16, "repair": 8, "lifecycle": 5,
         "recovery-gate": 12, "contract-persistence": 25, "contract-readiness": 8,
         "closure": 35, "reliability": 25, "production": 33}
BEFORE = {"recovery": (49, 1), "controls": (42, 8), "historical-remediated": (24, 1),
          "historical-readiness": (7, 1), "existing25": (25, 0), "closure": (35, 0),
          "contract-persistence": (25, 0), "contract-readiness": (8, 0), "production": (33, 0),
          "accounting": (16, 0), "root-review": (2, 6), "recovery-gate": (8, 4), "repair": (0, 8)}


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def prepare(scratch, output):
    captures = {}
    for path in sorted((scratch / "raw-evidence").glob("*.json")):
        if path.stem.startswith(("process-", "migration-", "runtime-")):
            continue
        captures[path.stem] = audit.read_capture(path)
    for family, counts in BEFORE.items():
        run = captures["before-" + family]
        assert (run["passed"], run["failed"]) == counts
    for family, count in FINAL.items():
        runs = [captures[f"final-{family}-run{n}"] for n in (1, 2)]
        for run in runs:
            assert run["run"] == run["passed"] == count and run["failed"] == 0
        assert [(c["name"], c["status"]) for c in runs[0]["cases"]] == [
            (c["name"], c["status"]) for c in runs[1]["cases"]]
    assert all(run["timeouts"] == 0 for run in captures.values())
    aliases = {}
    for run in captures.values():
        for token in re.findall(r'"(?:Token|LeaseToken)"\s*:\s*"([0-9a-fA-F-]{36})"', json.dumps(run)):
            aliases.setdefault(token, f"lease{len(aliases) + 1:04}")
    output.mkdir(parents=True, exist_ok=True)
    for name, run in captures.items():
        text = json.dumps(run, indent=2)
        for token, alias in aliases.items():
            text = text.replace(token, alias)
        (output / (name + ".json")).write_text(text + "\n", encoding="utf-8", newline="\n")
    lines = ["# Assignment 006.12 case results", "",
             "Failures from the baseline and intermediate build remain recorded. Each final family has two matching fresh Play runs.", "",
             "Repeated runs and subject aliases are execution evidence. They do not establish additional independent coverage."]
    for name, run in captures.items():
        lines += ["", "## " + name, "", "| Case | Result |", "| --- | --- |"]
        for case in run["cases"]:
            lines.append(f'| {case["name"]} | {case["status"].upper()} |')
    (output / "CASE_RESULTS.md").write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    summary = dict(captures=len(captures), executions=sum(r["run"] for r in captures.values()),
                   unexpectedRunnerTimeouts=0, baselineExecutions=sum(sum(v) for v in BEFORE.values()),
                   finalPerRun=sum(FINAL.values()), finalRepeats=2, finalFamilies=FINAL,
                   failedIntermediateCases={k: r["failed"] for k, r in captures.items() if k.startswith(("development-", "iteration2-")) and r["failed"]},
                   coverageNote="Case counts include overlapping historical assertions, fixture diagnostics and subject aliases. Repeats are not independent coverage.")
    (output / "summary.json").write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8", newline="\n")
    return summary


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scratch", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    print(json.dumps(prepare(args.scratch, args.output), indent=2))
