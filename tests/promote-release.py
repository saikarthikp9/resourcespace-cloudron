#!/usr/bin/env python3
import json
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / 'scripts/promote-release.py'


class PromotionTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.path = Path(self.temp.name) / 'CloudronVersions.json'
        self.catalog = {'stable': True, 'versions': {'2.0.0': {'manifest': {'version': '2.0.0', 'dockerImage': 'image@sha256:abc', 'title': 'Example'}, 'creationDate': 'old', 'ts': 'old', 'publishState': 'testing'}, '1.0.0': {'publishState': 'published'}}}
        self.path.write_text(json.dumps(self.catalog))

    def promote(self, version):
        return subprocess.run(['python3', str(SCRIPT), version], cwd=self.temp.name, text=True, capture_output=True)

    def test_promotes_only_state_and_timestamp(self):
        result = self.promote('2.0.0')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.strip(), 'image@sha256:abc')
        actual = json.loads(self.path.read_text())
        entry = actual['versions']['2.0.0']
        self.assertEqual(entry['publishState'], 'published')
        self.assertNotEqual(entry['ts'], 'old')
        entry['publishState'], entry['ts'] = 'testing', 'old'
        self.assertEqual(actual, self.catalog)

    def test_rejects_missing_and_non_testing_without_writes(self):
        before = self.path.read_text()
        for version in ('missing', '1.0.0', ''):
            self.assertNotEqual(self.promote(version).returncode, 0)
            self.assertEqual(self.path.read_text(), before)


if __name__ == '__main__':
    unittest.main()
