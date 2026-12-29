"""Offline checks for disposable runtime preparation."""
import hashlib
import json
from pathlib import Path
import tempfile
import unittest

from PrepareRuntime import prepare, ROOT


class RuntimePreparationTests(unittest.TestCase):
    def test_copy_and_all_source_commands(self):
        with tempfile.TemporaryDirectory() as temp:
            source = Path(temp) / "approved.rbxl"
            source.write_bytes(b"local place stand-in")
            before = hashlib.sha256(source.read_bytes()).hexdigest().upper()
            output = Path(temp) / "runtime"
            prepare(source, output)
            manifest = json.loads((output / "inputs.json").read_text(encoding="utf-8"))
            self.assertEqual(source.read_bytes(), (output / "Game.rbxl").read_bytes())
            self.assertEqual(manifest["sourceSha256"], before)
            self.assertEqual(manifest["commands"], 19)
            commands = list(output.glob("Install-*.lua"))
            self.assertEqual(len(commands), 19)
            for command in commands:
                text = command.read_text(encoding="utf-8")
                self.assertIn("game.PlaceId==0 and game.GameId==0", text)
                self.assertIn("not game.RunService:IsRunning()", text)
            for item in manifest["files"]:
                path = ROOT / item["path"]
                self.assertEqual(hashlib.sha256(path.read_bytes()).hexdigest().upper(), item["sha256"])

    def test_existing_output_is_preserved(self):
        with tempfile.TemporaryDirectory() as temp:
            source = Path(temp) / "approved.rbxl"
            source.write_bytes(b"source")
            output = Path(temp) / "runtime"
            output.mkdir()
            marker = output / "concurrent.txt"
            marker.write_text("preserve", encoding="utf-8")
            with self.assertRaises(FileExistsError):
                prepare(source, output)
            self.assertEqual(marker.read_text(encoding="utf-8"), "preserve")


if __name__ == "__main__":
    unittest.main()
