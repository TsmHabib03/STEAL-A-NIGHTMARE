"""Read-only Roblox binary/XML place inventory, with no embedded code execution.

Binary inspection is deliberately limited to chunk framing, INST, PRNT, SSTR,
and string properties. Other property arrays remain opaque and are SHA-256
hashed in full, preserving visibility of differences even for newer types.
Requires lz4 4.4.5 and zstandard 0.25.0 for compressed chunks.
"""
from __future__ import annotations

import argparse
import collections
import hashlib
import json
from pathlib import Path
import struct
import xml.etree.ElementTree as ET


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest().upper()


class Reader:
    def __init__(self, data: bytes):
        self.data, self.pos = data, 0

    def read(self, size: int) -> bytes:
        assert size >= 0 and self.pos + size <= len(self.data), "Truncated array"
        value = self.data[self.pos:self.pos + size]
        self.pos += size
        return value

    def u32(self) -> int:
        return struct.unpack("<I", self.read(4))[0]

    def string(self) -> str:
        return self.read(self.u32()).decode("utf-8")

    def refs(self, count: int) -> list[int]:
        data = self.read(count * 4)
        previous, result = 0, []
        for i in range(count):
            unsigned = int.from_bytes(bytes(data[j * count + i] for j in range(4)), "big")
            delta = (unsigned >> 1) ^ -(unsigned & 1)
            previous += delta
            result.append(previous)
        return result


def inspect_binary(data: bytes) -> dict:
    import lz4.block
    import zstandard

    assert data[:14] == b"<roblox!\x89\xff\r\n\x1a\n", "Unknown binary magic"
    version, class_count, instance_count = struct.unpack_from("<HII", data, 14)
    assert version == 0, f"Unsupported file version {version}"
    reader = Reader(data)
    reader.pos = 32
    classes, objects, columns, chunks, shared = {}, {}, [], [], []
    parent_count = None
    while reader.pos < len(data):
        kind = reader.read(4).rstrip(b"\x00").decode("ascii")
        compressed, uncompressed, reserved = reader.u32(), reader.u32(), reader.u32()
        raw = reader.read(compressed or uncompressed)
        if compressed:
            if raw[:4] == b"\x28\xb5\x2f\xfd":
                raw = zstandard.ZstdDecompressor().decompress(raw, max_output_size=uncompressed)
            else:
                raw = lz4.block.decompress(raw, uncompressed_size=uncompressed)
        assert len(raw) == uncompressed, f"Chunk size mismatch {kind}"
        chunks.append(dict(kind=kind, decodedBytes=len(raw), sha256=sha(raw), reserved=reserved))
        r = Reader(raw)
        if kind == "INST":
            cid, name = r.u32(), r.string()
            service = r.read(1)[0]
            count = r.u32()
            refs = r.refs(count)
            assert cid not in classes, "Duplicate class ID"
            classes[cid] = dict(name=name, refs=refs)
            for ref in refs:
                assert ref not in objects, "Duplicate instance reference"
                objects[ref] = dict(ref=ref, className=name, name=name, parent=-1)
            if service:
                r.read(count)
            assert r.pos == len(raw), "Unparsed INST tail"
        elif kind == "SSTR":
            assert r.u32() == 0, "Unsupported SSTR version"
            for _ in range(r.u32()):
                r.read(16)
                shared.append(r.read(r.u32()))
            assert r.pos == len(raw), "Unparsed SSTR tail"
        elif kind == "PROP":
            cid, name, ptype = r.u32(), r.string(), r.read(1)[0]
            assert cid in classes, "Property references unknown class"
            values = raw[r.pos:]
            columns.append(dict(classId=cid, className=classes[cid]["name"],
                                property=name, type=ptype, bytes=len(values), sha256=sha(values)))
            if name in ("Name", "Source", "LinkedSource"):
                refs = classes[cid]["refs"]
                assert ptype in (1, 0x1C), f"Unsupported {name} type {ptype}"
                for ref in refs:
                    if ptype == 1:
                        value = r.string()
                    else:
                        value = shared[r.u32()].decode("utf-8")
                    objects[ref][name.lower()] = value
                assert r.pos == len(raw), f"Unparsed {name} tail"
        elif kind == "PRNT":
            assert r.read(1) == b"\x00", "Unsupported PRNT version"
            parent_count = r.u32()
            refs, parents = r.refs(parent_count), r.refs(parent_count)
            for ref, parent in zip(refs, parents):
                assert ref in objects and (parent == -1 or parent in objects), "Unknown parent"
                objects[ref]["parent"] = parent
            assert r.pos == len(raw), "Unparsed PRNT tail"
        elif kind == "END":
            assert reader.pos == len(data), "Trailing data after END"
            break
    assert len(classes) == class_count and len(objects) == instance_count, "Header count mismatch"
    assert parent_count == instance_count and chunks[-1]["kind"] == "END", "Incomplete document"

    def full_path(ref: int, seen: set[int] | None = None) -> str:
        seen = set() if seen is None else seen
        assert ref not in seen, "Parent cycle"
        seen.add(ref)
        obj = objects[ref]
        if obj["parent"] == -1:
            return obj["name"]
        return full_path(obj["parent"], seen) + "." + obj["name"]

    for ref, obj in objects.items():
        obj["path"] = full_path(ref)
    scripts = []
    for obj in objects.values():
        if obj["className"] in ("Script", "LocalScript", "ModuleScript"):
            assert "source" in obj, "Script missing Source property"
            scripts.append(dict(path=obj["path"], className=obj["className"],
                                source=obj["source"], linkedSource=obj.get("linkedsource", "")))
    return dict(format="binary", instances=sorted(objects.values(), key=lambda o: o["ref"]),
                classes=dict(collections.Counter(o["className"] for o in objects.values())),
                scripts=sorted(scripts, key=lambda s: s["path"]), columns=columns, chunks=chunks)


def inspect_xml(data: bytes) -> dict:
    root = ET.fromstring(data)
    instances, scripts = [], []

    def walk(item: ET.Element, prefix: str = "") -> None:
        props = item.find("Properties")
        values = {} if props is None else {p.get("name"): p.text or "" for p in props}
        cls = item.get("class")
        name = values.get("Name", cls)
        path = f"{prefix}.{name}" if prefix else name
        instances.append(dict(path=path, className=cls, name=name))
        if cls in ("Script", "LocalScript", "ModuleScript"):
            assert "Source" in values, "XML script Source absent"
            scripts.append(dict(path=path, className=cls, source=values["Source"],
                                linkedSource=values.get("LinkedSource", "")))
        for child in item.findall("Item"):
            walk(child, path)

    for item in root.findall("Item"):
        walk(item)
    return dict(format="xml", instances=instances, scripts=scripts,
                classes=dict(collections.Counter(o["className"] for o in instances)))


def inspect(path: Path) -> dict:
    data = path.read_bytes()
    result = inspect_binary(data) if data.startswith(b"<roblox!") else inspect_xml(data)
    for script in result["scripts"]:
        script["normalizedSha256"] = sha(script["source"].replace("\r\n", "\n").encode())
    result.update(input=str(path), bytes=len(data), sha256=sha(data))
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", type=Path)
    parser.add_argument("output", type=Path, help="New JSON output, must not exist")
    args = parser.parse_args()
    result = inspect(args.input)
    with args.output.open("x", encoding="utf-8") as output:
        json.dump(result, output, indent=2)
    print(json.dumps(dict(input=str(args.input), instances=len(result["instances"]),
                         scripts=len(result["scripts"]), classes=result["classes"])))
