#!/bin/sh
# shellcheck disable=SC1090,SC1091,SC2034,SC2015,SC2016,SC2154
. "$(dirname "$0")/lib.sh"
sandbox

REAL_PATH=$PATH
rel=$TMP/root
mkdir -p "$TMP/pkg1"
sh "$ROOT/scripts/package.sh" "$TMP/pkg1" >/dev/null || { echo "package.sh failed"; exit 1; }
built=$(cat "$ROOT/VERSION")

# Fixture releases 1.0.0 and 1.0.1, repacked from whatever version the repo is at.
fixture() {
  mkdir -p "$rel/download/v$1" "$TMP/re-$1"
  (cd "$TMP/re-$1" && tar -xzf "$TMP/pkg1/fleet-$built.tar.gz" && { [ "$built" = "$1" ] || mv "fleet-$built" "fleet-$1"; } &&
    echo "$1" > "fleet-$1/VERSION" && tar -cf - "fleet-$1" | gzip -n > "$rel/download/v$1/fleet-$1.tar.gz")
  cp "$TMP/pkg1/install.sh" "$rel/download/v$1/"
  (cd "$rel/download/v$1" &&
    if command -v sha256sum >/dev/null 2>&1; then h=$(sha256sum "fleet-$1.tar.gz"); else h=$(shasum -a 256 "fleet-$1.tar.gz"); fi
    printf '%s  fleet-%s.tar.gz\n' "${h%% *}" "$1" > SHA256SUMS)
}
fixture 1.0.0
fixture 1.0.1

FLEET_BASE=file://$rel
export FLEET_BASE
INSTALL=$ROOT/install/install.sh
run() { out=$($SH "$INSTALL" "$@" </dev/null 2>&1); rc=$?; }
fh=$HOME/.local/share/fleet
reset_home() { rm -rf "$HOME"; mkdir -p "$HOME"; unset FLEET_HOME CLAUDE_CONFIG_DIR FLEET_VERSION; FLEET_BASE=file://$rel; export FLEET_BASE; }

case_name "1 --claude fresh"
FLEET_VERSION=1.0.0 run --claude
assert_eq "$rc" 0 "exit"
assert_eq "$(cat "$fh/VERSION")" 1.0.0 "VERSION"
assert_link_to "$HOME/.claude/skills/fleet" "$fh/skills/fleet"
assert_file "$HOME/.claude/skills/fleet/SKILL.md"
assert_contains "$out" 1.0.0

case_name "2 --codex --opencode"
reset_home
FLEET_VERSION=1.0.0 run --codex --opencode
assert_eq "$rc" 0 "exit"
assert_link_to "$HOME/.agents/skills/fleet" "$fh/skills/fleet"
assert_missing "$HOME/.claude/skills/fleet"

case_name "3 upgrade"
reset_home
FLEET_VERSION=1.0.0 run --claude
FLEET_VERSION=1.0.1 run --claude
assert_eq "$rc" 0 "exit"
assert_eq "$(cat "$fh/VERSION")" 1.0.1 "VERSION"
assert_file "$HOME/.claude/skills/fleet/SKILL.md"
assert_contains "$out" 1.0.0
assert_contains "$out" 1.0.1

case_name "4 detection without flags"
reset_home
mkdir "$HOME/.codex"
FLEET_VERSION=1.0.0 run
assert_eq "$rc" 0 "exit"
assert_link_to "$HOME/.agents/skills/fleet" "$fh/skills/fleet"
assert_missing "$HOME/.claude/skills/fleet"

case_name "5 existing real dir backed up"
reset_home
mkdir -p "$HOME/.claude/skills/fleet"
echo mine > "$HOME/.claude/skills/fleet/own.txt"
FLEET_VERSION=1.0.0 run --claude
assert_eq "$rc" 0 "exit"
assert_link_to "$HOME/.claude/skills/fleet" "$fh/skills/fleet"
set -- "$HOME"/.claude/skills/fleet.backup-*
assert_file "$1/own.txt"

case_name "6 tampered tarball"
reset_home
cp -R "$rel" "$TMP/bad"
echo junk >> "$TMP/bad/download/v1.0.1/fleet-1.0.1.tar.gz"
FLEET_BASE=file://$TMP/bad FLEET_VERSION=1.0.1 run --claude
assert_eq "$rc" 1 "exit"
assert_missing "$fh"
FLEET_VERSION=1.0.0 run --claude
FLEET_BASE=file://$TMP/bad FLEET_VERSION=1.0.1 run --claude
assert_eq "$rc" 1 "exit with prior install"
assert_eq "$(cat "$fh/VERSION")" 1.0.0 "prior VERSION"
assert_link_to "$HOME/.claude/skills/fleet" "$fh/skills/fleet"

case_name "7 uninstall"
reset_home
FLEET_VERSION=1.0.0 run --claude --codex
run --uninstall
assert_eq "$rc" 0 "exit"
assert_missing "$HOME/.claude/skills/fleet"
assert_missing "$HOME/.agents/skills/fleet"
assert_missing "$fh"
reset_home
FLEET_VERSION=1.0.0 run --codex
mkdir -p "$HOME/.claude/skills" "$TMP/elsewhere"
ln -s "$TMP/elsewhere" "$HOME/.claude/skills/fleet"
run --uninstall
assert_link_to "$HOME/.claude/skills/fleet" "$TMP/elsewhere"
assert_missing "$fh"

case_name "8 usage"
reset_home
run --bogus
assert_eq "$rc" 2 "exit for --bogus"
run --help
assert_eq "$rc" 0 "exit for --help"
run --lang es --help
assert_contains "$out" Uso

case_name "9 overrides"
reset_home
FLEET_HOME=$TMP/custom CLAUDE_CONFIG_DIR=$TMP/cc FLEET_VERSION=1.0.0 run --claude
assert_eq "$rc" 0 "exit"
assert_eq "$(cat "$TMP/custom/VERSION")" 1.0.0 "custom VERSION"
assert_link_to "$TMP/cc/skills/fleet" "$TMP/custom/skills/fleet"
assert_missing "$fh"

case_name "10 non-tty output has no ESC (no pty available; NO_COLOR itself not exercised)"
reset_home
FLEET_VERSION=1.0.0 run --claude
esc=$(printf '\033')
assert_not_contains "$out" "$esc"

case_name "11 FLEET_HOME non-fleet dir refused"
reset_home
mkdir -p "$TMP/precious"
echo keep > "$TMP/precious/data.txt"
FLEET_HOME=$TMP/precious FLEET_VERSION=1.0.0 run --claude
assert_eq "$rc" 1 "exit"
assert_file "$TMP/precious/data.txt"
assert_missing "$TMP/precious/VERSION"
FLEET_HOME=$TMP/precious run --uninstall
assert_eq "$rc" 1 "uninstall exit"
assert_file "$TMP/precious/data.txt"

case_name "12 every shared-folder flag links ~/.agents/skills and prints its own command"
for pair in 'codex|$fleet <task>' 'opencode|/fleet <task>' 'antigravity|/fleet <task>' 'kimi|/skill:fleet <task>' \
  'mimo|/fleet <task>' 'deepseek|/fleet <task>' 'cursor|/fleet <task>' 'grok|/fleet <task>' 'copilot|/fleet <task>' \
  'qwen|/fleet <task>' 'droid|/fleet <task>' 'kilo|/fleet <task>' 'kiro|/fleet <task>' 'auggie|/skill:fleet <task>'; do
  reset_home
  FLEET_VERSION=1.0.0 run "--${pair%%|*}"
  assert_eq "$rc" 0 "exit for --${pair%%|*}"
  assert_link_to "$HOME/.agents/skills/fleet" "$fh/skills/fleet"
  assert_missing "$HOME/.claude/skills/fleet"
  assert_contains "$out" "${pair#*|}"
done

case_name "13 detection by config folder"
for pair in '.gemini/config|Antigravity' '.kimi-code|Kimi Code' '.config/mimocode|MiMo Code' '.dsh|DeepSeek Harness' \
  '.cursor|Cursor' '.grok|Grok Build' '.qwen|Qwen Code' '.factory|Factory Droid' '.config/kilo|Kilo Code' \
  '.kiro|Kiro' '.augment|Auggie'; do
  reset_home
  mkdir -p "$HOME/${pair%%|*}"
  FLEET_VERSION=1.0.0 run --yes
  assert_eq "$rc" 0 "exit for ${pair%%|*}"
  assert_link_to "$HOME/.agents/skills/fleet" "$fh/skills/fleet"
  assert_contains "$out" "Found      ${pair#*|}"
done

case_name "14 nothing detected links nothing"
reset_home
FLEET_VERSION=1.0.0 run --yes
assert_eq "$rc" 0 "exit"
assert_missing "$HOME/.agents/skills/fleet"
assert_missing "$HOME/.claude/skills/fleet"
assert_contains "$out" "not linked into any harness"

case_name "15 flags link only what they name"
reset_home
mkdir -p "$HOME/.qwen" "$HOME/.claude"
FLEET_VERSION=1.0.0 run --kimi
assert_contains "$out" "Kimi Code"
assert_not_contains "$out" "Qwen Code ->"
assert_missing "$HOME/.claude/skills/fleet"

case_name "16 uninstall lists only the agent files that exist"
reset_home
FLEET_VERSION=1.0.0 run --kimi
mkdir -p "$HOME/.kimi-code/agents"
echo x > "$HOME/.kimi-code/agents/fleet-worker.md"
run --uninstall
assert_eq "$rc" 0 "exit"
assert_file "$HOME/.kimi-code/agents/fleet-worker.md"
assert_contains "$out" ".kimi-code/agents/fleet-worker.md"
assert_not_contains "$out" ".codex/agents"

PATH=$REAL_PATH
finish_tests
