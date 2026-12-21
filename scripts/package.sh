#!/bin/sh
# Usage: scripts/package.sh [outdir]   (default: dist)
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
out=${1:-dist}
version=$(cat "$root/VERSION")
name=fleet-$version

mkdir -p "$out"
out=$(cd "$out" && pwd)

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

mkdir -p "$stage/$name"
cp "$root/VERSION" "$root/LICENSE" "$stage/$name/"
cp -R "$root/skills" "$stage/$name/skills"
find "$stage/$name" -type d -exec chmod 755 {} +
find "$stage/$name" -type f -exec chmod 644 {} +

rm -f "$out/$name.tar.gz"
(cd "$stage" && tar -cf - "$name" | gzip -n -9 > "$out/$name.tar.gz")
cp "$root/install/install.sh" "$out/install.sh"

if command -v sha256sum >/dev/null 2>&1; then
  sum() { sha256sum "$1" | cut -d ' ' -f 1; }
else
  sum() { shasum -a 256 "$1" | cut -d ' ' -f 1; }
fi

{
  printf '%s  %s\n' "$(sum "$out/$name.tar.gz")" "$name.tar.gz"
  printf '%s  %s\n' "$(sum "$out/install.sh")" "install.sh"
} > "$out/SHA256SUMS"

ls -l "$out"
