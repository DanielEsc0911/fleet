#!/bin/sh
# Usage: scripts/npm-package.sh [outdir]   (default: dist-npm)
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
out=${1:-dist-npm}
version=$(cat "$root/VERSION")
marker=.fleet-npm-build

if [ -e "$out" ] && [ ! -f "$out/$marker" ]; then
  if [ ! -d "$out" ] || [ -n "$(ls -A "$out")" ]; then
    echo "refusing to replace $out: it is not a build of this script" >&2
    exit 1
  fi
fi

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
sh "$root/scripts/package.sh" "$stage" >/dev/null

rm -rf "$out"
release=$out/release/download/v$version
mkdir -p "$release"
: >"$out/$marker"
cp "$root/npm/package.json" "$root/npm/fleet.js" "$root/npm/README.md" "$root/LICENSE" "$stage/install.sh" "$out/"
cp "$stage/fleet-$version.tar.gz" "$stage/SHA256SUMS" "$release/"
chmod 755 "$out/fleet.js"

echo "$out"
