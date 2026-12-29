import json
from pathlib import Path
import tempfile
import unittest
from PrepareEvidence import array, read_capture


class EvidenceTests(unittest.TestCase):
    def capture(self, cases, **changes):
        result = dict(status="Complete", run=1, passed=1, failed=0, timeouts=0, cases=cases)
        result.update(changes)
        return [dict(content=[dict(type="text", text=json.dumps(result))], isError=False)]

    def read(self, value):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "capture.json"
            path.write_text(json.dumps(value), encoding="utf-8")
            return read_capture(path)

    def test_dense_transport_objects_are_sorted(self):
        self.assertEqual(array({"2": "b", "1": "a"}), ["a", "b"])

    def test_sparse_objects_are_rejected(self):
        with self.assertRaises(AssertionError):
            array({"2": "b"})

    def test_complete_capture_keeps_failures(self):
        result = self.read(self.capture([dict(name="case", status="fail")], passed=0, failed=1))
        self.assertEqual(result["failed"], 1)

    def test_missing_results_are_rejected(self):
        with self.assertRaises(AssertionError):
            self.read(self.capture([]))

    def test_duplicate_pages_are_rejected(self):
        page = self.capture([dict(name="case", status="pass")])
        with self.assertRaises(AssertionError):
            self.read(page + page)

    def test_transport_errors_are_rejected(self):
        page = self.capture([dict(name="case", status="pass")])
        page[0]["isError"] = True
        with self.assertRaises(AssertionError):
            self.read(page)


if __name__ == "__main__":
    unittest.main()
