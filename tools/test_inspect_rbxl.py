"""Synthetic parser checks. These do not execute or validate gameplay code."""
import struct
import unittest

import lz4.block
import zstandard

from inspect_rbxl import inspect_binary, inspect_xml


def string(value):
    data = value.encode()
    return struct.pack('<I', len(data)) + data


def chunk(kind, payload, compression=None):
    raw = payload
    if compression == 'lz4':
        raw = lz4.block.compress(payload, store_size=False)
    elif compression == 'zstd':
        raw = zstandard.ZstdCompressor().compress(payload)
    return kind.ljust(4, b'\0') + struct.pack('<III', len(raw) if compression else 0, len(payload), 0) + raw


def fixture(compression=None, source=True):
    header = b'<roblox!\x89\xff\r\n\x1a\n' + struct.pack('<HII', 0, 1, 1) + b'\0' * 8
    inst = struct.pack('<I', 0) + string('ModuleScript') + b'\0' + struct.pack('<I', 1) + b'\0' * 4
    name = struct.pack('<I', 0) + string('Name') + b'\x01' + string('Example')
    src = struct.pack('<I', 0) + string('Source') + b'\x01' + string('return 1')
    parents = b'\0' + struct.pack('<I', 1) + b'\0' * 4 + b'\0\0\0\x01'
    result = header + chunk(b'INST', inst, compression) + chunk(b'PROP', name, compression)
    if source:
        result += chunk(b'PROP', src, compression)
    return result + chunk(b'PRNT', parents, compression) + chunk(b'END', b'</roblox>')


class InspectionTests(unittest.TestCase):
    def test_uncompressed(self):
        value = inspect_binary(fixture())
        self.assertEqual(value['scripts'][0]['source'], 'return 1')
        self.assertEqual(value['instances'][0]['path'], 'Example')

    def test_lz4(self):
        self.assertEqual(inspect_binary(fixture('lz4'))['classes'], {'ModuleScript': 1})

    def test_zstd(self):
        self.assertEqual(inspect_binary(fixture('zstd'))['classes'], {'ModuleScript': 1})

    def test_missing_source_rejected(self):
        with self.assertRaises(AssertionError):
            inspect_binary(fixture(source=False))

    def test_truncation_rejected(self):
        with self.assertRaises(AssertionError):
            inspect_binary(fixture()[:-2])

    def test_xml(self):
        xml = b'<roblox><Item class="ModuleScript"><Properties><string name="Name">Example</string><ProtectedString name="Source">return 2</ProtectedString></Properties></Item></roblox>'
        self.assertEqual(inspect_xml(xml)['scripts'][0]['source'], 'return 2')


if __name__ == '__main__':
    unittest.main()
