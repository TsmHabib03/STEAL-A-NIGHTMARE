"""Verify preserved workspace state and the exact 006.11 tested inputs."""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
EVIDENCE = ROOT / "docs/evidence/assignment00611"
SCRATCH = ROOT / "scratch/assignment00611"
ALLOWED = {"src/server/ProfileService.lua", "README.md", "docs/DECISION_LOG.md"}


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def main():
    baseline = json.loads((EVIDENCE / "baseline.json").read_text(encoding="utf-8"))
    preserved, changed = [], []
    for entry in baseline["files"]:
        path = ROOT / entry["path"]
        actual = digest(path)
        if actual == entry["sha256"]:
            preserved.append(entry)
        else:
            assert entry["path"] in ALLOWED, f"unrelated tracked change {path}"
            changed.append(dict(path=entry["path"], before=entry["sha256"], after=actual))
    for entry in baseline["concurrent"]:
        assert digest(ROOT / entry["path"]) == entry["sha256"], entry["path"]
    assert {entry["path"] for entry in changed} == ALLOWED
    checked = {}
    for label in ("before", "before-gates", "after"):
        manifest = json.loads((EVIDENCE / f"{label}-inputs.json").read_text(encoding="utf-8"))
        for entry in manifest["files"]:
            path = Path(entry["path"])
            if label == "before" and path == ROOT / "tests/persistence-audit/BuildHarness.ps1":
                path = SCRATCH / "Builder-before.ps1"
            if label == "before" and path == ROOT / "src/server/ProfileService.lua":
                path = SCRATCH / "root-ad42c30.lua"
            assert digest(path) == entry["sha256"], f"tested input changed {path}"
        checked[label] = len(manifest["files"])
    result = dict(trackedBaseline=len(baseline["files"]), trackedPreserved=len(preserved),
                  intentionalChanges=changed, concurrentUntrackedPreserved=len(baseline["concurrent"]),
                  testedInputCounts=checked,
                  preservedFiles=preserved, concurrentFiles=baseline["concurrent"])
    (EVIDENCE / "workspace-verification.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print(f"PASS {len(preserved)} tracked baseline files preserved and {len(changed)} scoped changes")
    print(f"PASS {len(baseline['concurrent'])} concurrent untracked files preserved")
    print(f"PASS tested inputs {checked}")


if __name__ == "__main__":
    main()
