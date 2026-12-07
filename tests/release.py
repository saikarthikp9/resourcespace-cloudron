#!/usr/bin/env python3
"""Tests for release preparation using isolated catalog fixtures."""
import json
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / 'scripts/prepare-release.py'


class PrepareReleaseTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.write('CloudronVersions.json', json.dumps({'versions': {'1.9.9': {}, '1.10.2': {}, '0.99.0': {}}}))
        self.write('CloudronManifest.json', '{\n  "version": "1.9.9",\n  "title": "Example"\n}\n')
        self.write('CHANGELOG', '[Unreleased]\n\n- New feature.\n\n[1.10.2]\n\n- Old feature.\n')

    def write(self, name, content):
        (self.root / name).write_text(content)

    def run_release(self, increment):
        return subprocess.run(['python3', str(SCRIPT), increment], cwd=self.root, text=True, capture_output=True)

    def test_increments_and_notes(self):
        for increment, expected in [('patch', '1.10.3'), ('minor', '1.11.0'), ('major', '2.0.0')]:
            with self.subTest(increment=increment):
                self.setUp()
                result = self.run_release(increment)
                self.assertEqual(result.returncode, 0, result.stderr)
                self.assertEqual(result.stdout.strip(), expected)
                self.assertEqual(json.loads((self.root / 'CloudronManifest.json').read_text())['version'], expected)
                self.assertIn(f'[Unreleased]\n\n[{expected}]\n\n- New feature.', (self.root / 'CHANGELOG').read_text())

    def test_invalid_or_empty_input_does_not_change_files(self):
        for changelog in ('[Unreleased]\n\n[1.0.0]\n- old\n', '[1.0.0]\n- old\n', '[Unreleased]\n- a\n[Unreleased]\n- b\n', '[Unreleased]\n- a\n[1.10.3]\n- duplicate\n'):
            with self.subTest(changelog=changelog):
                self.write('CHANGELOG', changelog)
                before = (self.root / 'CloudronManifest.json').read_text()
                result = self.run_release('patch')
                self.assertNotEqual(result.returncode, 0)
                self.assertEqual((self.root / 'CloudronManifest.json').read_text(), before)
                self.assertEqual((self.root / 'CHANGELOG').read_text(), changelog)

    def test_invalid_catalog_version_fails(self):
        self.write('CloudronVersions.json', json.dumps({'versions': {'1.0.0-rc.1': {}}}))
        result = self.run_release('patch')
        self.assertNotEqual(result.returncode, 0)
        self.assertIn('invalid catalog version', result.stderr)


if __name__ == '__main__':
    unittest.main()
