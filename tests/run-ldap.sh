#!/usr/bin/env bash
set -euo pipefail

image=${1:?Usage: tests/run-ldap.sh <built-image>}
root=$(cd "$(dirname "$0")/.." && pwd)

docker run --rm --platform linux/amd64 --entrypoint /bin/bash -v "$root/tests:/tests:ro" "$image" -c \
    '/app/pkg/prepare-plugins.sh && test -f /app/pkg/builtin-plugins/rse_workflow/hooks/../../../include/language_functions.php && php -n -d extension=mbstring.so /tests/ldap-adapter.php && php -n -d extension=mbstring.so /tests/ldap-account-collision.php'
