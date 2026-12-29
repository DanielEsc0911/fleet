<p align="center">
  <a href="https://fleet.daer.dev">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="assets/hero-dark.webp">
      <img src="assets/hero-light.webp" width="100%" alt="fleet: Think big. Spend small. Ship more. One large triangle, the architect, wired to three smaller ones: the builder, the reviewer and the fixer.">
    </picture>
  </a>
</p>

<h1 align="center">fleet</h1>

<p align="center">
  Your main agent becomes the architect. It plans, briefs and judges,<br>
  while low-cost throwaway subagents build, review and fix in parallel waves.
</p>

<p align="center">
  <a href="https://github.com/DanielEsc0911/fleet/actions/workflows/ci.yml"><img src="https://github.com/DanielEsc0911/fleet/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI status"></a>
  <a href="./CHANGELOG.md"><img src="https://img.shields.io/github/v/release/DanielEsc0911/fleet?color=E4572E&label=release" alt="Latest release"></a>
  <a href="#harnesses"><img src="https://img.shields.io/badge/harnesses-Claude%20Code%20%7C%20OpenCode%20%7C%20Codex%20%7C%20more-1F8F8C" alt="Harnesses: Claude Code, OpenCode, Codex and more"></a>
  <a href="./LICENSE"><img src="https://img.shields.io/badge/license-MIT-12605F" alt="MIT license"></a>
</p>

<p align="center">
  <a href="https://fleet.daer.dev"><b>Website</b></a> ·
  <a href="#installation"><b>Install</b></a> ·
  <a href="#harnesses"><b>Harnesses</b></a> ·
  <a href="#use"><b>Use</b></a> ·
  <a href="./CHANGELOG.md"><b>Changelog</b></a>
</p>

```sh
curl -fsSL https://fleet.daer.dev/install.sh | sh
```

<p align="center"><sub>Free and MIT licensed. No servers, it's a skill file.</sub></p>

---

## How a wave runs

Every wave moves through the same phases. All builders go first, then one reviewer checks the whole wave, and only the tasks that failed get fixed.

```mermaid
flowchart LR
    A["Architect<br/>plan + briefs"] --> B1["Builder T1"] & B2["Builder T2"] & B3["Builder T3"]
    B1 & B2 & B3 --> V["Verify<br/>runs once"]
    V --> R["Reviewer<br/>whole wave"]
    R -- "FAIL T2" --> F["Fixer T2"]
    R -- PASS --> G["Gate<br/>re-verify"]
    F --> G
    G -. next wave .-> A
    classDef architect fill:#E4572E,stroke:#BC3A17,color:#190A05
    classDef crew fill:#1F8F8C,stroke:#12605F,color:#FFFFFF
    class A,V,G architect
    class B1,B2,B3,R,F crew
```

Orange runs on your main agent, teal on cheap subagents. If a wave touches risky ground (stored data, sync, concurrency, migrations, auth or money), the strong checker model reviews it instead. A fix goes back to the task's own builder where the harness allows it.

It's built for two things only: low token spend and long unattended runs.

## Harnesses

| Harness | Installer flag | Call it with |
| --- | --- | --- |
| Claude Code | `--claude` | `/fleet` |
| OpenCode | `--opencode` | `/fleet` |
| Codex | `--codex` | `$fleet` |

<sub>And more: Antigravity, Kimi Code, MiMo Code, Cursor, Grok Build, Copilot CLI, Qwen Code, Factory Droid, Kilo Code, Kiro, Auggie, DeepSeek Harness (experimental).</sub>

<details>
<summary><b>All harnesses and notes</b></summary>

| Harness | Installer flag | Call it with |
| --- | --- | --- |
| Claude Code | `--claude` | `/fleet` |
| OpenCode | `--opencode` | `/fleet` |
| Codex | `--codex` | `$fleet` |
| Antigravity | `--antigravity` | `/fleet` |
| Kimi Code | `--kimi` | `/skill:fleet` |
| MiMo Code | `--mimo` | `/fleet` |
| DeepSeek Harness (experimental) | `--deepseek` | `/fleet` |
| Cursor | `--cursor` | `/fleet` |
| Grok Build | `--grok` | `/fleet` |
| Copilot CLI | `--copilot` | `/fleet` |
| Qwen Code | `--qwen` | `/fleet` |
| Factory Droid | `--droid` | `/fleet` |
| Kilo Code | `--kilo` | `/fleet` |
| Kiro (CLI 3.7.1+) | `--kiro` | `/fleet` |
| Auggie | `--auggie` | `/skill:fleet` |

Claude Code, OpenCode and Codex are the original three. The rest follow each tool's own documentation. Of those, only Antigravity's CLI has been tried live so far, and only for loading the skill and the worker agent. If one misbehaves, [open an issue](https://github.com/DanielEsc0911/fleet/issues).

**Not supported:** Cline, Goose and Amp. They read the same skills folder, but their docs show no way to pin a model to a named subagent, which is the whole point of fleet.

Things to know per harness:

- **Kimi Code** ignores models in agent files. The init uses its subagent model pool instead, which applies to every subagent in Kimi. It shows you the change first.
- **DeepSeek Harness** is a developer preview without named agents. The init writes a `fleet-agents:` line to `~/.dsh/AGENTS.md`, and you turn on subagent model selection in its settings.
- **Cursor and Grok Build** can also load Claude Code's agent files. If you already use fleet in Claude Code, run `/fleet init` once in each so they get their own models.
- **Cursor's** `cursor-agent` CLI only reads project-level agents.
- **Copilot CLI** ignores per-agent models while the session model is Auto, and caps parallel agents by plan (2 on Free, 4 on Pro).
- **Gemini CLI** users on a personal plan have been moved to Antigravity by Google, so use that.

</details>

## Installation

### Quick install

```sh
curl -fsSL https://fleet.daer.dev/install.sh | sh
```

The installer is interactive. It asks about Claude Code, then about `~/.agents/skills`, the folder every other harness here reads. One link there serves them all, so linking for one makes fleet visible in the rest. It keeps one copy in `~/.local/share/fleet`. Re-run it to update.

Pass options after `sh -s --`:

```sh
curl -fsSL https://fleet.daer.dev/install.sh | sh -s -- --claude --codex
```

| Flag | Effect |
| --- | --- |
| `--claude`, `--codex`, `--kimi`, … | Link for these harnesses, with no prompts. Combine as many as you like. All flags are under [Harnesses](#harnesses), in "All harnesses and notes". |
| `-y`, `--yes` | No prompts. Link every detected harness. |
| `--uninstall` | Remove the links (only symlinks that point into fleet's home) and the installed copy. |
| `--lang en\|es` | Pick the installer language. |
| `-h`, `--help` | Print usage and the environment variables. |

| Environment variable | Meaning |
| --- | --- |
| `FLEET_VERSION` | Pin a version (a leading `v` is accepted). |
| `FLEET_HOME` | Install location. Default `${XDG_DATA_HOME:-$HOME/.local/share}/fleet`. |
| `FLEET_BASE` | Release base URL. Default `https://github.com/DanielEsc0911/fleet/releases`. |
| `FLEET_LANG` | `en` or `es`. |
| `CLAUDE_CONFIG_DIR` | Claude Code config dir. Default `~/.claude`. |
| `NO_COLOR` | Plain output. |

`--uninstall` keeps the agent files written by the init (see [First run](#first-run-one-time-init)) and lists them, so you can delete them by hand. The init's lines in Kimi's and Grok's `config.toml` and in DeepSeek's `AGENTS.md` stay too.

### npm

```sh
npx fleet-skill@latest
```

It runs the same installer with the same flags (`npx fleet-skill@latest --claude --codex`), and running it again updates. Needs Node 18+, `curl`, `tar` and `gzip` on macOS, Linux or WSL. The release files are bundled in the package, so nothing is fetched from GitHub. To pin a version, use `npx fleet-skill@x.y.z`; `FLEET_VERSION` is ignored here.

### skills CLI

```sh
npx skills add DanielEsc0911/fleet
```

### Claude Code (plugin)

```text
/plugin marketplace add DanielEsc0911/fleet
/plugin install fleet@fleet
```

This repo is its own plugin marketplace: the first command adds the GitHub repo, the second installs from it. fleet is not listed in Anthropic's plugin directory. To update, run `/plugin marketplace update fleet`, then update the plugin in `/plugin` and restart Claude Code.

The plugin namespaces the skill as `/fleet:fleet`. The installer (or a manual symlink) gives you plain `/fleet`.

### Manual (any harness)

Keep one copy and symlink it in:

```sh
git clone https://github.com/DanielEsc0911/fleet.git && cd fleet
mkdir -p ~/.agents/skills ~/.claude/skills
ln -s "$PWD/skills/fleet" ~/.agents/skills/fleet   # everything except Claude Code
ln -s "$PWD/skills/fleet" ~/.claude/skills/fleet   # Claude Code
```

For a single project instead: `.agents/skills/fleet`, plus `.claude/skills/fleet` symlinked to it.

### First run: one-time init

The first call in each harness runs a **one-time init** (`skills/fleet/init.md`). It proposes a cheap worker model and a strong checker model from that harness's own model list. You confirm them once, and it writes two native agent files (or the closest thing that harness has):

| Harness | Files (user-level) |
| --- | --- |
| Claude Code | `~/.claude/agents/fleet-worker.md`, `fleet-checker.md` |
| OpenCode | `~/.config/opencode/agents/fleet-worker.md`, `fleet-checker.md` |
| Codex | `~/.codex/agents/fleet-worker.toml`, `fleet-checker.toml` |
| The rest | See [`harnesses.md`](skills/fleet/harnesses.md) |

From then on the harness applies the models itself. SKILL.md only says "spawn `fleet-worker`", so it never names a model and never reads the init again unless you ask for it. Several harnesses in one repo don't collide, because each one keeps its binding in its own home folder. Use project-level agent files only if you want a team to share one binding.

To change your mind later, run `/fleet init` on its own. It shows the current models and backing skills next to the defaults, and you keep them, change any, or reset them all. You can also edit the agent files by hand.

Auto-invocation is off: `agents/openai.yaml` handles Codex and `disable-model-invocation` handles the harnesses that support it. MiMo Code ignores that field, and Kilo Code, Kiro and Auggie don't document it. There, the skill's description tells the agent to wait for your call.

## Use

```text
/fleet <task>               auto: plan + plan check only when the work needs it
/fleet plan <task>          always plan + plan check
/fleet go <task>            no planning, straight to dispatch
/fleet go docs/plan.md      execute an existing plan as-is
/fleet go .fleet/plan.md    resume an interrupted run (finished tasks are skipped)
/fleet init                 change or reset the default models and backing skills
```

In Codex, use `$fleet` instead of `/fleet`. In Kimi Code and Auggie, use `/skill:fleet`. Through the Claude Code plugin, use `/fleet:fleet`.

For corrections after a run, use `/fleet go <what's wrong>` in the same session. `.fleet/` doesn't depend on the harness, so you can start a run in one tool and resume it in another. Run only one fleet per working tree at a time.

Scratch files go to `.fleet/`: the plan, per-task briefs, reviews and verify logs. Add that folder to your global gitignore.

## Backing skills (optional, swappable)

Fleet owns *who runs and when*. You can plug in any skill for *how to plan, build and review*. Nothing is enforced. Add one line to an instructions file:

```text
fleet: planner=writing-plans builder=subagent-driven-development reviewer=subagent-driven-development
```

The project line (`CLAUDE.md`/`AGENTS.md`) beats the user-level line, and arguments beat both: `/fleet plan planner=my-planner <task>`. User-level files are per harness (`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.config/opencode/AGENTS.md`, and so on), which is what you want: each harness only names skills it actually has installed. Use `none` to force the built-in behaviour. If a named skill is missing, fleet falls back to built-in and says so in the report.

Where a backing skill's process clashes with fleet (no parallel builders, same-agent fix loops, review-until-approved, "which approach?" questions, workers committing), fleet wins. Workers use the skill as a rubric, not as a process.

Token note: planners that put complete code in the plan (superpowers' `writing-plans` does) make the architect write the code. Workers then just copy it in and test it. Quality goes up, and so does the expensive model's output. That's your call.

## Where the tokens actually go

- **Cold starts and exploration.** Each subagent starts blank, so its brief carries the context the architect already gathered: decisions, gotchas and the relevant code excerpts. That way workers don't survey the repo again.
- **Copied conversations.** Some harnesses can hand a subagent your whole conversation (Codex does by default), and it is billed again on every turn. Fleet turns that off.
- **Too many agents.** Every agent has a fixed startup cost, and the architect pays for every reply. So one coherent change is one task, tests and docs included, each wave gets one review, and leftover work goes back to the same builder instead of a new agent.
- **Waiting.** Each time the architect wakes up, its whole context is billed again. So it waits for a phase to finish instead of polling, and workers report once, at the end.
- **Orchestrator context.** Workers reply in ≤5 lines and reviewers reply with one line. Briefs, findings and test logs live in files, so the expensive model doesn't re-read finished work unless something conflicts.
- **Duplicate test runs.** The full verify runs once per phase, by the architect, not once per worker.
- **Redos.** A vague brief costs a whole extra group. The bar is that a cold agent can finish its task from its brief alone.
- **Loops and lost progress.** Every retry is capped, and results are recorded in `## Status`. After compaction, the run resumes instead of redoing finished tasks.

### Early numbers

One real feature in Codex, two runs each way, same main model at the same effort. Costs are tokens at public API prices, every agent included.

| Average of two runs | Solo | fleet |
| --- | --- | --- |
| Cost | $4.29 | **$2.32** |
| Time | **11.3 min** | 14.8 min |
| Quality (0-100) | 83 | 84.5 |

So about 46% cheaper, about 31% slower, and no real quality difference. It's a small sample from one task, and the scoring wasn't blind.

## Limits

- **Needs subagents with fresh context.** Without them, one agent plays every role in sequence. You lose context isolation and reviewer independence, which is most of the value. In that case, hand the plan to an inline executor skill (e.g. `executing-plans`) instead.
- **Needs a verify command.** Without build or tests, the reviewer is just another LLM opinion.
- **Codex needs a restart** after the init before the new agents can be spawned, because it only reads agent files at session start. Claude Code and OpenCode pick them up live. For the others, the init tells you if a restart is needed.

## Updating

- Installer: re-run the same command. It shows `from X → Y`. Links and the init's agent files are untouched.
- npm: `npx fleet-skill@latest`.
- Claude Code plugin: run `/plugin marketplace update fleet`, then update the plugin in `/plugin` and restart Claude Code.
- Symlink installs from a clone: `git pull`.

## Repository layout

| Path | Contents |
| --- | --- |
| `skills/fleet/` | The skill: `SKILL.md`, `init.md`, `harnesses.md`, `agents/openai.yaml` |
| `.claude-plugin/` | Claude Code plugin and marketplace manifests |
| `.codex-plugin/` | Codex plugin manifest |
| `.agents/plugins/` | Agents marketplace manifest |
| `install/install.sh` | The interactive installer and updater |
| `npm/` | The `fleet-skill` npm package |
| `scripts/` | Release packaging and version bump |
| `scripts/npm-package.sh` | Builds the npm package |
| `tests/` | Installer and packaging tests |

## Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md) and [AGENTS.md](./AGENTS.md).

## License

fleet is an independent project, not affiliated with any of the tools it runs in.

MIT. See [LICENSE](./LICENSE).
