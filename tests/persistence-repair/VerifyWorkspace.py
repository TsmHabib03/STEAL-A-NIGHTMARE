"""Verify protected files, concurrent work and exact final tested source."""
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ALLOWED = {"README.md", "docs/DECISION_LOG.md", "docs/DEVELOPMENT_ROADMAP.md",
           "docs/TECHNICAL_ARCHITECTURE.md", "src/client/NightmareClient.client.lua",
           "src/server/CollectionService.lua", "src/server/ProfileService.lua",
           "src/server/DataStoreAdapter.lua", "src/server/MockPersistence.lua", "src/server/StorageConfig.lua"}


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def main():
    scratch = ROOT / "scratch/assignment00612"
    evidence = ROOT / "docs/evidence/assignment00612"
    baseline = json.loads((ROOT / "scratch/assignment00611/baseline.json").read_text(encoding="utf-8"))
    preserved, changed = [], []
    for item in baseline["files"]:
        actual = digest(ROOT / item["path"])
        if actual == item["sha256"]:
            preserved.append(item)
        else:
            assert item["path"] in ALLOWED, item["path"]
            changed.append(dict(path=item["path"], before=item["sha256"], after=actual))
    assert {item["path"] for item in changed} == ALLOWED
    for item in baseline["concurrent"]:
        assert digest(ROOT / item["path"]) == item["sha256"], item["path"]
    tested = {}
    for label in ("repro-before", "final-v2"):
        manifest = scratch / label / "repair-manifest.json"
        data = json.loads(manifest.read_text(encoding="utf-8-sig"))
        for item in data["files"]:
            assert digest(Path(item["path"])) == item["sha256"], item["path"]
        tested[label] = len(data["files"])
        (evidence / (label + "-inputs.json")).write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
    runtime = json.loads((scratch / "gameplay/inputs.json").read_text(encoding="utf-8"))
    for item in runtime["files"]:
        assert digest(ROOT / item["path"]) == item["sha256"], item["path"]
    for number in (1, 2):
        result = json.loads((evidence / f"runtime-run{number}.json").read_text(encoding="utf-8"))
        assert result["Runtime"]["Status"] == "Complete"
        assert len(result["Runtime"]["Cases"]) == 28
        assert all(case["Passed"] for case in result["Runtime"]["Cases"])
        assert result["Observation"]["Status"] == "Complete"
        assert result["Observation"]["Wraps"] == 3 and result["Observation"]["MaximumPivotDelta"] == 0
        assert result["Observation"]["MinimumTracks"] == result["Observation"]["MaximumTracks"] == 1
        assert result["Checkpoint"]["Status"] == "Complete" and result["Checkpoint"]["Checkpoint"]
        assert result["Replay"]["Replay"]["Ok"]
    result = dict(baselineHead=baseline["head"], trackedBaseline=len(baseline["files"]),
                  trackedPreserved=len(preserved), intentionalChanges=changed,
                  concurrentPreserved=baseline["concurrent"], preservedFiles=preserved,
                  testedInputs=tested, gameplayInputs=runtime)
    (evidence / "workspace-verification.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    paths = [*ROOT.glob("src/**/*.lua"), *ROOT.glob("tests/persistence-repair/**/*")]
    hashes = [dict(path=str(p.relative_to(ROOT)).replace("\\", "/"), sha256=digest(p))
              for p in paths if p.is_file() and "__pycache__" not in p.parts]
    (evidence / "source-sha256.json").write_text(json.dumps(hashes, indent=2) + "\n", encoding="utf-8")
    print(f"PASS {len(preserved)}/{len(baseline['files'])} tracked baseline files preserved, {len(changed)} scoped changes")
    print(f"PASS {len(baseline['concurrent'])} concurrent files, final test inputs and both gameplay regressions")


if __name__ == "__main__":
    main()
