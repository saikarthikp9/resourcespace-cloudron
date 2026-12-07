#!/bin/bash
set -eu -o pipefail

# The optional paths allow the same assembly logic to be tested without a container.
builtin=${1:-/app/pkg/builtin-plugins}
custom=${2:-/app/data/plugins}
runtime=${3:-/run/resourcespace/plugins}

mkdir -p "$custom"
rm -rf -- "$runtime"
mkdir -p "$runtime"
shopt -s nullglob dotglob
for entry in "$builtin"/*; do
    ln -s -- "$entry" "$runtime/${entry##*/}"
done
for entry in "$custom"/*; do
    [[ -d "$entry" && ! -L "$entry" ]] || continue
    name=${entry##*/}
    if [[ -e "$runtime/$name" || -L "$runtime/$name" ]]; then
        echo "Ignoring custom plugin '$name': name is reserved by a built-in plugin." >&2
        continue
    fi
    ln -s -- "$entry" "$runtime/$name"
done
