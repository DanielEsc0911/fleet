#!/bin/sh
# Runs shellcheck (if present) and every tests/*.test.sh.
cd "$(dirname "$0")/.." || exit 1
fail=0
if command -v shellcheck >/dev/null 2>&1; then
  if shellcheck -s sh install/install.sh scripts/*.sh tests/*.sh; then
    echo "ok   shellcheck"
  else
    echo "FAIL shellcheck"
    fail=1
  fi
else
  echo "shellcheck not found, skipped"
fi
total=0
bad=0
for t in tests/*.test.sh; do
  total=$((total + 1))
  if sh "$t"; then
    echo "ok   $t"
  else
    echo "FAIL $t"
    bad=$((bad + 1))
  fi
done
echo "$((total - bad))/$total test files passed"
[ "$bad" -eq 0 ] && [ "$fail" -eq 0 ]
