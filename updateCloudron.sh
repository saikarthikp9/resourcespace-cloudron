#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
    echo "Usage: $0 <cloudron-app> <registry-image:tag>" >&2
    exit 1
fi

cd "$(dirname "$0")"
image="$2"

docker buildx build --platform linux/amd64 --tag "$image" --push .
docker buildx imagetools inspect "$image"
cloudron update --app "$1" --image "$image"
