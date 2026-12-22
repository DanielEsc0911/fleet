#!/bin/sh
# Usage: scripts/bump-version.sh <x.y.z> | --check
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
manifests=".claude-plugin/plugin.json .claude-plugin/marketplace.json .codex-plugin/plugin.json npm/package.json"

manifest_version() {
  sed -n 's/^.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*$/\1/p' "$root/$1" | head -n 1
}

if [ "${1:-}" = "--check" ]; then
  want=$(cat "$root/VERSION")
  bad=0
  for f in $manifests; do
    got=$(manifest_version "$f")
    if [ "$got" != "$want" ]; then
      echo "mismatch: $f has $got, VERSION has $want"
      bad=1
    fi
  done
  exit "$bad"
fi

new=${1:-}
case $new in
  [0-9]*.[0-9]*.[0-9]*) ;;
  *) echo "usage: $0 <x.y.z> | --check" >&2; exit 2 ;;
esac
if ! printf '%s\n' "$new" | grep -Eq '^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$'; then
  echo "not a valid x.y.z version: $new" >&2
  exit 2
fi

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

printf '%s\n' "$new" > "$tmp"
cat "$tmp" > "$root/VERSION"
echo "VERSION"

for f in $manifests; do
  sed 's/\("version"[[:space:]]*:[[:space:]]*"\)[^"]*"/\1'"$new"'"/' "$root/$f" > "$tmp"
  cat "$tmp" > "$root/$f"
  echo "$f"
done
