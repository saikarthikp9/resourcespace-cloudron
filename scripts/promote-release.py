#!/usr/bin/env python3
"""Promote a testing catalog entry without changing its manifest or image."""
import email.utils
import json
import sys
from pathlib import Path


def main():
    if len(sys.argv) != 2 or not sys.argv[1].strip():
        raise SystemExit('Promotion failed: provide the exact testing version')
    path = Path('CloudronVersions.json')
    catalog = json.loads(path.read_text())
    version = sys.argv[1]
    entry = catalog.get('versions', {}).get(version)
    if not isinstance(entry, dict):
        raise SystemExit(f'Promotion failed: version {version} is not in the catalog')
    if entry.get('publishState') != 'testing':
        raise SystemExit(f'Promotion failed: version {version} is not in testing state')
    image = entry.get('manifest', {}).get('dockerImage')
    if not isinstance(image, str) or not image:
        raise SystemExit(f'Promotion failed: version {version} has no image')
    entry['publishState'] = 'published'
    entry['ts'] = email.utils.formatdate(usegmt=True)
    path.write_text(json.dumps(catalog, indent=4, ensure_ascii=False) + '\n')
    print(image)


if __name__ == '__main__':
    main()
