#!/bin/bash
set -euo pipefail

php /app/pkg/configure-s3-stage.php
if [[ -L /app/data/s3-offload-stage ]]; then
    echo 'S3 Offload staging path must not be a symlink.' >&2
    exit 1
fi
if [[ ! -e /app/data/s3-offload-stage ]]; then
    install -d -m 700 -o www-data -g www-data /app/data/s3-offload-stage
fi
gosu www-data:www-data php /app/pkg/ensure-s3-schema.php
