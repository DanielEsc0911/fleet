# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses [Semantic Versioning](https://semver.org/).

## [1.2.0] - 2026-12-29

### Changed
- Briefs carry the context the architect already gathered, code excerpts included, so workers don't survey the repo again.
- One coherent change is one task, tests and docs included. Fleet splits only into parts that share no new interface.
- One reviewer per wave instead of one per task, and one review per wave.
- Unfinished work, fixes and red checks go back to the task's own builder where the harness can message a finished agent. No tasks or waves are added once building starts.
- The architect waits for a whole phase instead of polling, and workers report once, at the end.
- The checker model reviews waves that touch stored data, sync, concurrency, migrations, auth or money. If you set fleet up before this version, run `/fleet init` once to update the checker's instructions.

### Added
- README: early cost, time and quality numbers against working solo.

### Fixed
- Codex workers no longer receive a copy of the architect's whole conversation.

## [1.1.2] - 2026-12-23

### Added
- Plugin icon and marketplace description.
- README: install with the skills CLI.

### Fixed
- `SKILL.md` frontmatter is valid YAML again, so `npx skills add` no longer skips the skill.

## [1.1.1] - 2026-12-22

### Changed
- New README and more search keywords for the npm package.
- Version tags now publish `fleet-skill` to npm from GitHub Actions, after the GitHub release.

## [1.1.0] - 2026-12-22

### Added
- `/fleet init` shows the current worker and checker models and backing skills, and lets you keep, change or reset them.
- Support for Antigravity, Kimi Code, MiMo Code, Cursor, Grok Build, Copilot CLI, Qwen Code, Factory Droid, Kilo Code, Kiro and Auggie, plus experimental support for DeepSeek Harness. Each has an installer flag and a section in `harnesses.md`.
- npm package `fleet-skill`: `npx fleet-skill@latest` installs and updates the skill.

### Changed
- The installer asks once about `~/.agents/skills`, which every harness except Claude Code shares, instead of asking per harness.
- `--uninstall` lists only the agent files that exist.
- The README matches the landing page: Ember banners for light and dark, and a wave diagram.

## [1.0.2] - 2026-12-21

### Changed
- New tagline: "Think big. Spend small. Ship more." in the README and Codex plugin.
- Mark asset and plugin brand colour use the Ember palette.
- The installer uses Ember vermilion and teal for its banner and text on truecolor terminals, with a 256-colour fallback.

## [1.0.1] - 2026-12-21

### Changed
- New four-triangle mark: the architect and its crew. It's used in the README assets and in the installer's terminal art.
- The installer's `--lang` now rejects a missing or unknown value, and Spanish step labels fit their column.

## [1.0.0] - 2026-12-21

### Added
- The `fleet` skill: architect mode that plans, then dispatches builder, reviewer and fixer subagents in parallel waves.
- `init` setup for the fleet worker and checker agents.
- Plugin manifests for Claude Code and Codex, and a Codex marketplace entry.
- Interactive installer and updater with SHA-256 verification.
- Test suite.
