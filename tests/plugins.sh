#!/bin/bash
set -eu -o pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/builtin/simpleldap" "$work/custom/simpleldap" "$work/custom/example" "$work/run"
touch "$work/builtin/simpleldap/builtin" "$work/custom/simpleldap/custom" "$work/custom/example/example.yaml"
ln -s "$work/custom/example" "$work/custom/link"

bash "$root/prepare-plugins.sh" "$work/builtin" "$work/custom" "$work/run/plugins"
test -f "$work/run/plugins/simpleldap/builtin"
test ! -e "$work/run/plugins/simpleldap/custom"
test -f "$work/run/plugins/example/example.yaml"
test ! -e "$work/run/plugins/link"
rm -rf "$work/custom/example"
mkdir "$work/custom/other"
bash "$root/prepare-plugins.sh" "$work/builtin" "$work/custom" "$work/run/plugins"
test ! -e "$work/run/plugins/example"
test -d "$work/run/plugins/other"
echo 'Plugin assembly checks passed.'
