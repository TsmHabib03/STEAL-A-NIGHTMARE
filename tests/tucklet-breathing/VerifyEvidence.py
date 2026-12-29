"""Read-only 006.8 evidence and preservation checks. No Roblox connection."""
import argparse
import ast
import hashlib
import json
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
NAME = "NM001_Tucklet_Breathing_TR_0068_Candidate01"
BONES = {"Root", "Puff", "Corner_L", "Corner_R", "Carry"}


def read(path):
    return json.loads((ROOT / path).read_text(encoding="utf-8-sig"))


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def vector(value):
    return value if isinstance(value, list) else [value[str(i)] for i in range(1, 13)]


def verify():
    checks = []
    baseline = read("docs/evidence/assignment0068-baseline.json")
    allowed = {"README.md", "docs/DECISION_LOG.md"}
    changed, preserved = [], []
    for row in baseline["files"]:
        actual = sha(ROOT / row["path"])
        if actual != row["sha256"]:
            assert row["path"] in allowed, row["path"]
            changed.append(row["path"])
        else:
            preserved.append(row)
    assert set(changed) == allowed, changed
    checks.append("All tracked baseline bytes preserved except two documented status updates")
    for row in baseline["concurrent"]:
        assert sha(ROOT / row["path"]) == row["sha256"], row["path"]
    checks.append("Concurrent QA, audit, design and images preserved")
    disposable = ROOT / baseline["scratch"] / "Tucklet-0068-Disposable.rbxl"
    disposable_available = disposable.exists()
    if disposable_available:
        assert sha(disposable) == sha(ROOT / "Forgotten-Dreamyard-006-UNIFIED-FULLMAP.rbxl")
        checks.append("Disposable file equals FULLMAP")
    data = read(f"assets/animations/{NAME}/{NAME}.json")
    assert len(data["frames"]) == 97 and data["duration"] == 4 and data["fps"] == 24
    assert data["approval"] == "REQUIRES_USER_REVIEW_NOT_PRODUCTION"
    assert data["staticFingerprintOriginal"] == data["staticFingerprintCandidate"]
    assert data["sourceSha256"] == sha(ROOT / "blender/models/NM001_Tucklet_v003.blend")
    checks.append("Candidate has correct identity, source provenance, timing and static fingerprint")
    binding = read("docs/evidence/assignment0068-binding.json")
    assert data["targetModelScale"] == binding["ModelScale"]
    tree = ET.parse(ROOT / f"assets/animations/{NAME}/{NAME}.rbxmx")
    frames = tree.getroot().findall("./Item/Item")
    assert len(frames) == 97
    maximum_xml_error = 0
    for i, (row, frame) in enumerate(zip(data["frames"], frames)):
        assert abs(row["time"]-i/24) < 1e-10
        assert set(row["poses"]) == BONES
        poses = [item for item in frame.iter("Item") if item.get("class") == "Pose"]
        assert len(poses) == 5
        for pose in poses:
            props = pose.find("Properties")
            name = props.find("string[@name='Name']").text
            values = [float(c.text) for c in props.find("CoordinateFrame")]
            desired = row["poses"][name]
            decoded = [v*data["targetModelScale"] if j < 3 else v for j,v in enumerate(values)]
            maximum_xml_error = max(maximum_xml_error, max(abs(a-b) for a,b in zip(decoded, desired)))
            if name != "Puff" or i in (0, 96):
                assert max(abs(a-b) for a,b in zip(desired, [0,0,0,1,0,0,0,1,0,0,0,1])) < 1e-10
    assert maximum_xml_error < 1e-10
    checks.append("All 485 XML poses decode to desired JSON offsets with canonical-scale compensation")
    checks.append("Only Puff moves and both clip endpoints are neutral")
    audit = read("docs/evidence/assignment0068-export-audit.json")
    assert audit["originalFingerprint"] == audit["candidateFingerprint"] == data["staticFingerprintOriginal"]
    assert not audit["savedAssets"] and audit["hashesBefore"] == audit["hashesAfter"]
    for path, digest in audit["hashesBefore"].items():
        assert sha(ROOT / path) == digest
    checks.append("Read-only reinspection confirms preserved mesh topology, coordinates, UVs, weights and rest rig")
    for key in ("authored", "exportedFbx"):
        item = audit[key]
        assert item["vertices"] == 1296 and item["triangles"] == 2572
        assert item["frameRange"][1]-item["frameRange"][0] == 96 and item["fps"] == 24
        assert item["meshLoopClosureMaximum"] < 1e-6
        assert item["parentRelativeTranslationMaximum"]["Puff"] > 0.06
        assert item["parentRelativeRotationMaximumRadians"]["Puff"] > 0.006
        for curve in item["curves"]:
            if curve["path"].endswith(".scale"):
                assert max(abs(row[1]-1) for row in curve["keys"]) < 2e-6
    checks.append("Blend and reimported FBX contain supported motion, identity scale and exact mesh loop closure")
    runtime = read("docs/evidence/assignment0068-runtime.json")
    initial, hatch, place = [runtime[key][0] for key in ("initial-state", "hatch", "place")]
    assert initial["Ok"] and initial["State"]["Coins"] == 100
    assert hatch["Ok"] and hatch["State"]["Coins"] == 0 and len(hatch["State"]["Creatures"]) == 1
    assert place["Ok"] and place["State"]["Rate"] == 1 and place["State"]["Creatures"][0]["Slot"] == 1
    checks.append("Normal hatch and placement succeeded without injected economy state")
    loops = runtime["final-loops"][0]
    assert loops["Status"] == "Complete" and loops["Wraps"] == 6 and 24 <= loops["Elapsed"] < 27
    assert loops["Samples"] > 500 and loops["BoneMaximumDelta"]["Puff"] > 0.06
    assert all(loops["BoneMaximumDelta"][bone] == 0 for bone in BONES-{"Puff"})
    neutral = runtime["final-neutral"][0]
    seams = loops["Seams"]
    seams = seams if isinstance(seams, list) else seams.values()
    for seam in seams:
        assert vector(seam["Pivot"]) == vector(neutral["Pivot"])
        assert max(abs(v) for v in vector(seam["Bones"]["Puff"])[:3]) < 0.0001
    checks.append("Six bounded Play loops moved Puff, retained the pivot and returned near neutral at every seam")
    peak = runtime["final-expansion"][0]
    peak_errors = [abs(a-b) for a,b in zip(vector(peak["Bones"]["Puff"]), data["frames"][48]["poses"]["Puff"])]
    # Preserve separate unit-bearing and dimensionless engine conversion errors.
    # These measured tolerances cover CFrame/animation orientation compression.
    assert max(peak_errors[:3]) < 2e-6
    assert max(peak_errors[3:]) < 2e-5
    consistency = runtime["sequence-consistency"][0]
    assert consistency["PoseCount"] == 485 and consistency["MaximumDecodedError"] < 1e-7
    checks.append("Corrected actual Play peak and temporary clip match desired transforms")
    cleanup = runtime["cleanup"][0]
    assert cleanup["RemainingTracks"] == 0 and cleanup["TemporarySequenceRemoved"]
    regression = runtime["final-regression"][0]
    assert regression["State"]["Ok"] and regression["State"]["State"]["Rate"] == 1
    assert len(regression["State"]["State"]["Creatures"]) == 1
    assert abs(regression["BottomGap"]) < 1e-5
    checks.append("Cleanup and continued-income/alignment regression passed")
    for path in (ROOT/"tests/tucklet-breathing").glob("*.py"):
        ast.parse(path.read_text(encoding="utf-8"))
    ast.parse((ROOT/"blender/scripts/TuckletBreathingCandidate0068.py").read_text())
    checks.append("New Python scripts parse successfully")
    return dict(checks=checks, checkCount=len(checks), preservedTrackedFiles=len(preserved),
                intentionalUpdates=changed, concurrentFiles=len(baseline["concurrent"]),
                protectedHashes=preserved, maximumXmlDecodeError=maximum_xml_error,
                disposableVerified=disposable_available,
                peakTranslationError=max(peak_errors[:3]), peakRotationComponentError=max(peak_errors[3:]))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    result = verify()
    for check in result["checks"]:
        print("PASS", check)
    if not result["disposableVerified"]:
        print("SKIPPED disposable scratch comparison, file is absent")
    print(f"{result['checkCount']} checks passed. Visual approval is a separate human review.")
    if args.output:
        args.output.write_text(json.dumps(result, indent=2)+"\n", encoding="utf-8")
