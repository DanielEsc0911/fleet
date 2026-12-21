#!/bin/sh
# shellcheck disable=SC1090,SC1091,SC2034,SC2015,SC2154
. "$(dirname "$0")/lib.sh"
sandbox
S=$ROOT/skills/fleet

case_name "skill frontmatter"
fm=$(sed -n '1,/^---$/{p;}; 2,/^---$/{p;}' "$S/SKILL.md" | head -n 20)
assert_contains "$fm" "name: fleet"
assert_contains "$fm" "disable-model-invocation: true"
assert_contains "$fm" "description:"
grep -Eiq 'sonnet|opus|haiku|gpt-' "$S/SKILL.md" && bad "SKILL.md names a concrete model"

case_name "support files"
assert_file "$S/init.md"
assert_file "$S/agents/openai.yaml"
grep -q 'allow_implicit_invocation: false' "$S/agents/openai.yaml" || bad "openai.yaml lacks allow_implicit_invocation: false"

case_name "manifests parse"
for f in .claude-plugin/plugin.json .claude-plugin/marketplace.json .codex-plugin/plugin.json; do
  if command -v node >/dev/null 2>&1; then
    node -e 'JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"))' "$ROOT/$f" || bad "bad JSON $f"
  elif command -v python3 >/dev/null 2>&1; then
    python3 -m json.tool "$ROOT/$f" >/dev/null || bad "bad JSON $f"
  else
    echo "note: no node or python3, JSON check skipped"
  fi
done

case_name "versions in sync"
sh "$ROOT/scripts/bump-version.sh" --check || bad "bump-version --check failed"

case_name "package contents"
sh "$ROOT/scripts/package.sh" "$TMP/pkg" >/dev/null || bad "package.sh failed"
v=$(cat "$ROOT/VERSION")
got=$(tar -tzf "$TMP/pkg/fleet-$v.tar.gz" | sed 's:/$::' | sort)
want=$( (printf 'fleet-%s\nfleet-%s/LICENSE\nfleet-%s/VERSION\nfleet-%s/skills\n' "$v" "$v" "$v" "$v"
  (cd "$ROOT" && find skills/fleet | sed "s:^:fleet-$v/:")) | sort)
assert_eq "$got" "$want" "tarball file list"
assert_file "$TMP/pkg/install.sh"
assert_file "$TMP/pkg/SHA256SUMS"

finish_tests
