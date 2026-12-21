# Contributing

Thanks for helping. Keep changes small and focused.

- `skills/fleet/SKILL.md` is the product, and every line costs tokens in every run. Keep it lean. Never name models in it.
- Shell is POSIX `sh`, tested under `dash`, and must pass `shellcheck -s sh`.
- Run `sh tests/run.sh` before opening a PR.
- Bump the version only with `scripts/bump-version.sh <x.y.z>`; never edit version fields by hand.
- Add an entry to `CHANGELOG.md` under `## [Unreleased]`.

Report security issues privately, see `SECURITY.md`.
