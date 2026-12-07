#!/usr/bin/env python3
"""Prepare manifest and changelog for a catalog-based release."""
import json
import re
import sys
from pathlib import Path


def fail(message):
    raise SystemExit(f"Release preparation failed: {message}")


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in ('patch', 'minor', 'major'):
        fail('expected increment: patch, minor, or major')
    catalog = json.loads(Path('CloudronVersions.json').read_text())
    versions = catalog.get('versions')
    if not isinstance(versions, dict) or not versions:
        fail('catalog must contain at least one version')
    parsed = []
    for version in versions:
        if not re.fullmatch(r'(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)', version):
            fail(f'invalid catalog version: {version}')
        parsed.append(tuple(map(int, version.split('.'))))
    major, minor, patch = max(parsed)
    increment = sys.argv[1]
    if increment == 'major':
        major, minor, patch = major + 1, 0, 0
    elif increment == 'minor':
        minor, patch = minor + 1, 0
    else:
        patch += 1
    version = f'{major}.{minor}.{patch}'
    if version in versions:
        fail(f'version {version} already exists in catalog')

    changelog_path = Path('CHANGELOG')
    changelog = changelog_path.read_text()
    headings = list(re.finditer(r'^\[Unreleased\][ \t]*$', changelog, re.MULTILINE))
    if len(headings) != 1:
        fail('CHANGELOG must contain exactly one [Unreleased] section')
    heading = headings[0]
    following = re.search(r'^\[[^\n]+\][ \t]*$', changelog[heading.end():], re.MULTILINE)
    section_end = heading.end() + following.start() if following else len(changelog)
    notes = changelog[heading.end():section_end]
    if not notes.strip():
        fail('the [Unreleased] section has no release notes')
    if re.search(rf'^\[{re.escape(version)}\][ \t]*$', changelog, re.MULTILINE):
        fail(f'CHANGELOG already contains version {version}')

    manifest_path = Path('CloudronManifest.json')
    manifest_text = manifest_path.read_text()
    manifest = json.loads(manifest_text)
    old_version = manifest.get('version')
    if not isinstance(old_version, str):
        fail('manifest version is missing or invalid')
    updated, count = re.subn(r'("version"\s*:\s*)' + re.escape(json.dumps(old_version)),
                             lambda match: match.group(1) + json.dumps(version), manifest_text, count=1)
    if count != 1:
        fail('could not update manifest version')
    manifest_path.write_text(updated)
    changelog_path.write_text(changelog[:heading.start()] + f'[Unreleased]\n\n[{version}]' + changelog[heading.end():])
    print(version)


if __name__ == '__main__':
    main()
