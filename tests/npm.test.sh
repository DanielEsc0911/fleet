#!/bin/sh
# shellcheck disable=SC1090,SC1091,SC2034,SC2015,SC2154
. "$(dirname "$0")/lib.sh"
sandbox
if ! command -v node >/dev/null 2>&1; then
  echo "note: no node, npm package test skipped"
  exit 0
fi

v=$(cat "$ROOT/VERSION")
pkg="$TMP/with space/pkg"
mkdir -p "$TMP/with space"
fh=$HOME/.local/share/fleet
run() { out=$(node "$pkg/fleet.js" "$@" </dev/null 2>&1); rc=$?; }

case_name "assembled files"
sh "$ROOT/scripts/npm-package.sh" "$pkg" >/dev/null || { echo "npm-package.sh failed"; exit 1; }
got=$(cd "$pkg" && find . -type f | sed 's:^\./::' | LC_ALL=C sort)
want=$(printf '%s\n' .fleet-npm-build LICENSE README.md fleet.js install.sh package.json \
  "release/download/v$v/SHA256SUMS" "release/download/v$v/fleet-$v.tar.gz" | LC_ALL=C sort)
assert_eq "$got" "$want" "file list"

case_name "version matches"
assert_eq "$(node -p 'require(process.argv[1]).version' "$pkg/package.json")" "$v" "package version"

case_name "install from a path with a space"
FLEET_VERSION=0.0.1 FLEET_BASE=file:///nowhere
export FLEET_VERSION FLEET_BASE
run --claude
assert_eq "$rc" 0 "exit"
assert_eq "$(cat "$fh/VERSION")" "$v" "VERSION ignores the environment"
assert_link_to "$HOME/.claude/skills/fleet" "$fh/skills/fleet"
assert_file "$HOME/.claude/skills/fleet/SKILL.md"

case_name "second run"
run --claude
assert_eq "$rc" 0 "exit"

case_name "exit code passes through"
run --bogus
assert_eq "$rc" 2 "exit"

case_name "uninstall"
run --uninstall
assert_eq "$rc" 0 "exit"
assert_missing "$fh"
assert_missing "$HOME/.claude/skills/fleet"

case_name "rebuild"
sh "$ROOT/scripts/npm-package.sh" "$pkg" >/dev/null || bad "rebuild failed"

case_name "refuses a foreign outdir"
mkdir "$TMP/mine"
echo keep >"$TMP/mine/own.txt"
sh "$ROOT/scripts/npm-package.sh" "$TMP/mine" >/dev/null 2>&1 && bad "replaced a foreign folder"
assert_file "$TMP/mine/own.txt"

finish_tests
