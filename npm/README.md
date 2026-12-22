<p align="center">
  <a href="https://fleet.daer.dev">
    <img src="https://raw.githubusercontent.com/DanielEsc0911/fleet/main/assets/hero-light.webp" width="100%" alt="fleet: Think big. Spend small. Ship more.">
  </a>
</p>

<h1 align="center">fleet</h1>

<p align="center">
  Your main agent becomes the architect. It plans, briefs and judges,<br>
  while low-cost throwaway subagents build, review and fix in parallel waves.
</p>

<p align="center">
  <a href="https://www.npmjs.com/package/fleet-skill"><img src="https://img.shields.io/npm/v/fleet-skill?color=E4572E&label=npm" alt="npm version"></a>
  <a href="https://github.com/DanielEsc0911/fleet/actions/workflows/ci.yml"><img src="https://github.com/DanielEsc0911/fleet/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI status"></a>
  <a href="https://github.com/DanielEsc0911/fleet/blob/main/LICENSE"><img src="https://img.shields.io/badge/license-MIT-12605F" alt="MIT license"></a>
</p>

<p align="center">
  <a href="https://fleet.daer.dev"><b>Website</b></a> ·
  <a href="https://github.com/DanielEsc0911/fleet#readme"><b>Docs</b></a> ·
  <a href="https://github.com/DanielEsc0911/fleet/blob/main/CHANGELOG.md"><b>Changelog</b></a>
</p>

## Install

```sh
npx fleet-skill@latest
```

It asks which harnesses to link. Run it again to update.

To skip the questions, name them: `npx fleet-skill@latest --claude --codex`. `--uninstall` removes fleet, and `--help` lists every flag.

Needs Node 18+, `curl`, `tar` and `gzip` on macOS, Linux or WSL.

## Works with

Claude Code, OpenCode, Codex and more.

<sub>Antigravity, Kimi Code, MiMo Code, Cursor, Grok Build, Copilot CLI, Qwen Code, Factory Droid, Kilo Code, Kiro, Auggie, DeepSeek Harness (experimental). [Flags and notes for each](https://github.com/DanielEsc0911/fleet#harnesses).</sub>

## Use

```text
/fleet <task>         plans first only when the work needs it
/fleet plan <task>    always plan, and check the plan
/fleet go <task>      no planning, straight to work
/fleet init           change the worker and checker models
```

In Codex, use `$fleet`. In Kimi Code and Auggie, use `/skill:fleet`.

The first call in each harness proposes a cheap worker model and a strong checker model. You confirm them once.

## How a wave runs

1. **Build:** one fresh subagent per task, all in parallel.
2. **Verify:** your build and tests run once.
3. **Review:** a separate subagent checks each task.
4. **Fix:** only where a review failed.
5. **Gate:** build and tests run again before the next wave.

---

<sub>Free and MIT licensed. No servers, it's a skill file. fleet is an independent project, not affiliated with any of the tools it runs in.</sub>
