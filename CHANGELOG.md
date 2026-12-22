# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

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
