# shellcheck disable=SC2034,SC2015,SC2154
# Sourced by tests. Helpers, sandbox and counters.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
FAILS=0
CASE=""

case_name() { CASE=$1; }
bad() { echo "FAIL [$CASE] $1"; FAILS=$((FAILS + 1)); }
assert_eq() { [ "$1" = "$2" ] || bad "${3:-values differ}: expected '$2', got '$1'"; }
assert_file() { [ -f "$1" ] || bad "missing file $1"; }
assert_missing() { [ ! -e "$1" ] && [ ! -L "$1" ] || bad "should not exist: $1"; }
assert_link_to() {
  if [ ! -L "$1" ]; then bad "not a symlink: $1"; return; fi
  assert_eq "$(readlink "$1")" "$2" "link target of $1"
}
assert_contains() {
  case $1 in *"$2"*) ;; *) bad "output lacks '$2'" ;; esac
}
assert_not_contains() {
  case $1 in *"$2"*) bad "output has unexpected '$2'" ;; esac
}

# A PATH with only the tools the scripts need, so no real claude/codex/opencode is found.
make_path() {
  mkdir -p "$1"
  for c in sh dash curl tar gzip sha256sum shasum perl awk sed grep mkdir mv rm ln cp chmod cat date uname \
    wc tr cut head tail mktemp sleep printf env readlink find stty sort ls dirname basename tput od stat id \
    expr kill true false test node python3 touch; do
    p=$(command -v "$c" 2>/dev/null) || continue
    case $p in /*) ln -sf "$p" "$1/$c" ;; esac
  done
}

sandbox() {
  TMP=$(mktemp -d)
  trap 'rm -rf "$TMP"' EXIT HUP INT TERM
  HOME=$TMP/home
  mkdir -p "$HOME"
  export HOME
  unset XDG_DATA_HOME XDG_CONFIG_HOME CLAUDE_CONFIG_DIR FLEET_HOME FLEET_VERSION FLEET_LANG FLEET_BASE
  NO_COLOR=1
  export NO_COLOR
  make_path "$TMP/bin"
  PATH=$TMP/bin
  export PATH
  if command -v dash >/dev/null 2>&1; then SH="dash"; else SH="sh"; fi
}

finish_tests() {
  if [ "$FAILS" -eq 0 ]; then exit 0; fi
  echo "$FAILS assertion(s) failed"
  exit 1
}
