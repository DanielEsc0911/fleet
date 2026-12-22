# Agent guide

Contributor notes for agents working on this repo.

## Layout

| Path | Purpose |
| --- | --- |
| `skills/fleet/` | The skill: `SKILL.md`, `init.md`, `harnesses.md` (every harness beyond the first three), `agents/openai.yaml` |
| `VERSION` | Single version source |
| `.claude-plugin/` | Claude Code `plugin.json` and `marketplace.json` |
| `.codex-plugin/plugin.json` | Codex plugin manifest |
| `.agents/plugins/marketplace.json` | Codex marketplace entry |
| `assets/` | Brand mark and the README banners |
| `install/install.sh` | Interactive POSIX sh installer/updater |
| `scripts/bump-version.sh` | Sets `VERSION` and manifest versions; `--check` verifies them |
| `scripts/package.sh` | Builds release assets (tarball, `install.sh`, `SHA256SUMS`) |
| `npm/` | The `fleet-skill` npm package |
| `scripts/npm-package.sh` | Builds the npm package |
| `tests/` | Test suite, run with `sh tests/run.sh` |
| `docs/releasing.md` | Release steps |
| `.github/` | Issue and PR templates, workflows |
| `CHANGELOG.md`, `CONTRIBUTING.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `LICENSE` | Community files |

## Golden rules

- `SKILL.md` content is the product. Keep it terse; every line costs tokens in every run.
- Never name models in `SKILL.md`.
- The installer is POSIX `sh`, tested under `dash`.
- Facts on the landing page come from this repo's README.

## Verify

`sh tests/run.sh`
