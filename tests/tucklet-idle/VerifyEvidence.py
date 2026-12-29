"""Verify 006.7 observations and protected bytes without contacting Roblox."""
import argparse
import ast
import hashlib
import json
from pathlib import Path
import re
import subprocess


ROOT = Path(__file__).resolve().parents[2]


def read(path):
    return json.loads((ROOT / path).read_text(encoding="utf-8-sig"))


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def verify():
    checks = []
    baseline = read("docs/evidence/assignment0067-baseline.json")
    allowed = {"README.md", "docs/DECISION_LOG.md"}
    records = []
    for row in baseline["files"]:
        actual = sha(ROOT / row["path"])
        matches = actual == row["sha256"]
        assert matches or row["path"] in allowed, row["path"]
        records.append(dict(row, currentSha256=actual, matchesBaseline=matches))
    assert {row["path"] for row in records if not row["matchesBaseline"]} == allowed
    checks.append("All baseline files preserved except the two documented status updates")
    concurrent = []
    for row in baseline["concurrent"]:
        actual = sha(ROOT / row["path"])
        assert actual == row["sha256"], row["path"]
        concurrent.append(dict(row, currentSha256=actual, matchesBaseline=True))
    checks.append("All concurrent files preserved, including tracked QA in the baseline")
    fullmap = ROOT / "Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl"
    assert sha(fullmap) == sha(ROOT / baseline["scratch"] / "Tucklet-0067-Disposable.rbxl")
    checks.append("Disposable place remained byte-identical to FULLMAP")
    data = read("docs/evidence/assignment0067-deformation.json")
    assert data["savedAssets"] is False
    assert data["sourceHashesBefore"] == data["sourceHashesAfter"]
    for path, digest in data["sourceHashesBefore"].items():
        assert sha(ROOT / path) == digest
    checks.append("Blender and FBX audit saved no approved assets")
    for name in ("source", "exportedFbx"):
        item = data[name]
        assert item["vertices"] == 1296 and item["triangles"] == 2572
        assert item["polygons"] == (1178 if name == "source" else 2572)
        hierarchy = {bone["name"]: bone for bone in item["hierarchy"]}
        assert set(hierarchy) == {"Root", "Puff", "Corner_L", "Corner_R", "Carry"}
        assert hierarchy["Puff"]["children"] == []
        assert all(hierarchy[bone]["parent"] == "Root" for bone in hierarchy if bone != "Root")
        assert item["evaluatedFrames"] == 97 and item["fps"] == 24
        varying = [curve for curve in item["curves"]
                   if max(p[1] for p in curve["keys"])-min(p[1] for p in curve["keys"]) > 1e-6]
        assert len(varying) == 3
        assert all(curve["path"] == 'pose.bones["Puff"].scale' for curve in varying)
        assert max(item["parentRelativeTranslationMaximum"].values()) < 1e-7
        assert max(item["parentRelativeRotationMaximumRadians"].values()) < 1e-7
        assert item["fullyPuffWeightedVertices"] == 696
        assert item["rigidDistanceCounterexample"]["absoluteChange"] > 0.08
        assert item["bestRigidFitOnFullyPuffWeightedVertices"]["rmsError"] > 0.03
        assert item["meshLoopClosureMaximum"] < 1e-6
    checks.append("Both approved sources retain scale motion and the inspected hierarchy")
    checks.append("Rigid-distance and best-fit evidence support the conversion limitation")
    runtime = read("docs/evidence/assignment0067-runtime.json")
    initial, hatch, placed = (runtime[key][0] for key in ("initial", "hatch", "place"))
    assert initial["Ok"] and initial["State"]["Coins"] == 100
    assert hatch["Ok"] and hatch["State"]["Coins"] == 0
    assert len(hatch["State"]["Creatures"]) == 1
    assert placed["Ok"] and placed["State"]["Rate"] == 1
    assert placed["State"]["Creatures"][0]["Slot"] == 1
    assert placed["State"]["Creatures"][0]["Bound"]
    checks.append("Normal starter hatch and slot-one placement succeeded")
    server = runtime["server-final"][0]
    client = runtime["client-final"][0]["Playback"]
    for playback in (server, client):
        assert playback["Status"] == "Complete"
        result = playback["Result"]
        assert result["OriginalTracks"] == [] and result["DeltaSelfTest"]
        assert result["Samples"] > 300 and 8 <= result["Elapsed"] < 10.5
        assert result["TimeWraps"] >= 2 and result["DidLoopEvents"] >= 2
        assert len(result["Tracks"]) == 1
        track = result["Tracks"][0]
        assert track["Playing"] and track["Looped"] and track["Priority"] == "Enum.AnimationPriority.Idle"
        assert abs(track["Length"]-4) < 1e-5 and track["Weight"] == 1
        assert len(result["BoneMaximumDelta"]) == 5
        assert set(result["BoneMaximumDelta"].values()) == {0}
        assert set(result["WorldMaximumDelta"].values()) == {0}
        assert max(pose["MaximumDelta"] for pose in result["Poses"].values()) < 1e-10
    checks.append("Independent server and client probes loaded and looped the unchanged clip")
    checks.append("Both probes measured zero bone movement, preserving the BLOCKED result")
    validation = {case["Name"]: case for case in runtime["client-final"][0]["Validation"]}
    assert len(validation) == 5
    assert all(case["Valid"] == (name == "Valid references") for name, case in validation.items())
    checks.append("All five diagnostic reference-validation cases returned expected results")
    cleanup = runtime["cleanup"][0]
    assert cleanup["RemovedTemporarySequence"] and cleanup["RemainingTracks"] == 0
    assert abs(cleanup["PedestalGap"]) < 1e-5
    assert all(abs(a-b) < 1e-5 for a, b in zip(cleanup["Size"], (4.98, 3.01, 3.4067876)))
    final = runtime["final-state"][0]["State"]
    assert final["Coins"] > 0 and final["Rate"] == 1 and len(final["Creatures"]) == 1
    assert final["Placements"] == placed["State"]["Placements"]
    checks.append("Diagnostic cleanup, display bounds, pedestal alignment and continuing income verified")
    inventory = read("docs/evidence/assignment0067-edit-inventory.json")
    assert inventory["PlaceId"] == 0 and inventory["GameId"] == 0
    assert 'Adapter = "Mock"' in inventory["StorageConfig"]
    assert inventory["AnimationReferences"] == [] and inventory["TemporarySequenceAbsent"]
    assert not any(script["PlaybackReference"] for script in inventory["EmbeddedScripts"])
    checks.append("Local mock configuration and missing production playback were recorded")
    documents = [ROOT / "README.md", ROOT / "docs/DECISION_LOG.md",
                 ROOT / "docs/ASSIGNMENT_006_7_TUCKLET_IDLE_ANIMATION_RUNTIME_REPORT.md",
                 ROOT / "tests/tucklet-idle/README.md"]
    links = 0
    for document in documents:
        for link in re.findall(r"\]\(([^)]+)\)", document.read_text(encoding="utf-8")):
            if "://" not in link and not link.startswith("#"):
                assert (document.parent / link.split("#")[0]).resolve().exists(), (document, link)
                links += 1
    for path in (ROOT / "docs/evidence").glob("assignment0067-*.json"):
        json.loads(path.read_text(encoding="utf-8-sig"))
    for path in (ROOT / "tests/tucklet-idle").glob("*.py"):
        ast.parse(path.read_text(encoding="utf-8"))
    assert subprocess.check_output(["git", "branch", "--show-current"], cwd=ROOT, text=True).strip() == "main"
    subprocess.run(["git", "diff", "--check"], cwd=ROOT, check=True)
    scratch = ROOT / baseline["scratch"]
    build_output = (scratch / "build.txt").read_text(encoding="utf-8-sig")
    test_output = (scratch / "inspector-tests.txt").read_text(encoding="utf-8-sig")
    scanner_output = (scratch / "gitleaks.txt").read_text(encoding="utf-8-sig")
    assert (scratch / "RootBuild.rbxlx").stat().st_size > 0
    assert "Built project" in build_output
    assert "Ran 6 tests" in test_output and "OK" in test_output
    assert json.loads((scratch / "gitleaks.json").read_text(encoding="utf-8-sig")) == []
    assert "no leaks found" in scanner_output
    checks.append("Documentation links, JSON, Python syntax, main branch and whitespace verified")
    scoped = [path for path in (ROOT / "tests/tucklet-idle").glob("*") if path.is_file()]
    scoped += [path for path in (ROOT / "docs/evidence").glob("assignment0067-*")
               if path.name != "assignment0067-verification.json"]
    scoped.append(ROOT / "docs/ASSIGNMENT_006_7_TUCKLET_IDLE_ANIMATION_RUNTIME_REPORT.md")
    return dict(verdict="BLOCKED", meaning="Audit assertions pass while the animation acceptance criterion fails",
                checks=[dict(name=name, status="PASS") for name in checks], linksChecked=links,
                baselineFiles=records, concurrentFiles=concurrent,
                scopedFiles=[dict(path=str(path.relative_to(ROOT)).replace("\\", "/"), sha256=sha(path))
                             for path in sorted(scoped)],
                localTooling=dict(rootBuild=build_output, inspectorTests=test_output,
                                  secretScan=scanner_output, secretFindings=[]),
                summary=dict(baselineFiles=len(records), preserved=len(records)-len(allowed),
                             documentationUpdates=len(allowed), concurrentUntrackedFiles=len(concurrent)))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    result = verify()
    if args.output:
        output = args.output.resolve()
        assert output.suffix == ".json"
        assert (ROOT / "docs/evidence") in output.parents or (ROOT / "scratch") in output.parents
        assert output.name not in {row["path"].split("/")[-1] for row in result["baselineFiles"]}
        output.write_text(json.dumps(result, indent=2)+"\n", encoding="utf-8")
    for check in result["checks"]:
        print(check["status"], check["name"])
    print(f"Audit assertions {len(result['checks'])}/{len(result['checks'])} PASS")
    print("Animation verdict BLOCKED")
