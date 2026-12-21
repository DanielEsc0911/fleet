<p align="center">
  <img src="assets/fleet-mark.svg" width="96" alt="fleet">
</p>

<h1 align="center">fleet</h1>

<p align="center">
  <b>One architect. A fleet of cheap hands.</b><br>
  A small orchestration skill for Claude Code, OpenCode and Codex: your main agent plans, briefs and judges, and cheap throwaway subagents do the work.
</p>

<p align="center">
  <a href="https://github.com/DanielEsc0911/fleet/actions/workflows/ci.yml"><img src="https://github.com/DanielEsc0911/fleet/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI status"></a>
</p>

<p align="center">
  <a href="https://fleet.daer.dev">Website</a> ·
  <a href="#installation">Install</a> ·
  <a href="#use">Use</a> ·
  <a href="./CHANGELOG.md">Changelog</a>
</p>

---

## How it works

Your main agent acts as the architect: it plans, briefs and judges. A fleet of cheap, throwaway subagents does the actual work. Each wave runs in phases: all builders, then all reviewers, then fixers only where needed, then a gate.

```text
architect: plan, briefs
   |
   v
builders (parallel) --> verify --> reviewers (parallel) --> fixers (only on FAIL) --> gate
                                                                                       |
                                                              next wave <--------------+
```

It's built for two things only: low token spend and long unattended runs.

## Installation

Installation differs by harness. The quick installer covers all three.

### Quick install (all harnesses)

```sh
curl -fsSL https://fleet.daer.dev/install.sh | sh
```

The installer is interactive. It asks which detected harnesses to link, and keeps one copy in `~/.local/share/fleet`. Re-run it to update.

Pass options after `sh -s --`:

```sh
curl -fsSL https://fleet.daer.dev/install.sh | sh -s -- --claude --codex
```

| Flag | Effect |
| --- | --- |
| `--claude`, `--codex`, `--opencode` | Link exactly these harnesses, with no prompts. Repeatable. |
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

`--uninstall` keeps the agent files written by the init (see [First run](#first-run-one-time-init)). Delete them by hand if you want them gone.

### Claude Code (plugin)

```text
/plugin marketplace add DanielEsc0911/fleet
/plugin install fleet@fleet
```

The plugin namespaces the skill as `/fleet:fleet`. The installer (or a manual symlink) gives you plain `/fleet`.

### Codex

Run the quick installer with `--codex`, or link it yourself:

```sh
git clone https://github.com/DanielEsc0911/fleet.git ~/.local/src/fleet
mkdir -p ~/.agents/skills
ln -s ~/.local/src/fleet/skills/fleet ~/.agents/skills/fleet
```

Invoke it as `$fleet <task>`.

### OpenCode

Run the quick installer with `--opencode`, or link it into the same place Codex uses:

```sh
git clone https://github.com/DanielEsc0911/fleet.git ~/.local/src/fleet
mkdir -p ~/.agents/skills
ln -s ~/.local/src/fleet/skills/fleet ~/.agents/skills/fleet
```

Invoke it as `/fleet <task>`.

### Manual (any harness)

Keep one copy and symlink it in:

```sh
git clone https://github.com/DanielEsc0911/fleet.git && cd fleet
mkdir -p ~/.agents/skills ~/.claude/skills
ln -s "$PWD/skills/fleet" ~/.agents/skills/fleet   # Codex + OpenCode
ln -s "$PWD/skills/fleet" ~/.claude/skills/fleet   # Claude Code
```

For a single project instead: `.agents/skills/fleet`, plus `.claude/skills/fleet` symlinked to it.

### First run: one-time init

The first `/fleet` (or `$fleet` in Codex) in each harness runs a **one-time init** (`skills/fleet/init.md`). It proposes a cheap worker model and a strong checker model from that harness's own model list. You confirm them once, and it writes two native agent files:

| Harness | Files (user-level) |
| --- | --- |
| Claude Code | `~/.claude/agents/fleet-worker.md`, `fleet-checker.md` |
| OpenCode | `~/.config/opencode/agents/fleet-worker.md`, `fleet-checker.md` |
| Codex | `~/.codex/agents/fleet-worker.toml`, `fleet-checker.toml` |

From then on the harness applies the models itself. SKILL.md only says "spawn `fleet-worker`", so it never names a model and never reads the init again. Three harnesses in one repo don't collide, because each one keeps its binding in its own home folder. Use project-level agent files only if you want a team to share one binding. To change models later, edit those agent files, or delete them to re-run the init.

Auto-invocation is off: `disable-model-invocation` handles Claude Code and OpenCode, and `agents/openai.yaml` handles Codex. The skill only runs when you call it.

## Use

```text
/fleet <task>               auto: plan + plan check only when the work needs it
/fleet plan <task>          always plan + plan check
/fleet go <task>            no planning, straight to dispatch
/fleet go docs/plan.md      execute an existing plan as-is
/fleet go .fleet/plan.md    resume an interrupted run (finished tasks are skipped)
```

In Codex, use `$fleet` instead of `/fleet`. Through the Claude Code plugin, use `/fleet:fleet`.

For corrections after a run, use `/fleet go <what's wrong>` in the same session. `.fleet/` doesn't depend on the harness, so you can start a run in one tool and resume it in another. Run only one fleet per working tree at a time.

Scratch files go to `.fleet/`: the plan, per-task briefs, reviews and verify logs. Add that folder to your global gitignore.

## Backing skills (optional, swappable)

Fleet owns *who runs and when*. You can plug in any skill for *how to plan, build and review*. Nothing is enforced. Add one line to an instructions file:

```text
fleet: planner=writing-plans builder=subagent-driven-development reviewer=subagent-driven-development
```

The project line (`CLAUDE.md`/`AGENTS.md`) beats the user-level line, and arguments beat both: `/fleet plan planner=my-planner <task>`. User-level files are per harness (`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.config/opencode/AGENTS.md`), which is what you want: each harness only names skills it actually has installed. Use `none` to force the built-in behaviour. If a named skill is missing, fleet falls back to built-in and says so in the report.

Where a backing skill's process clashes with fleet (no parallel builders, same-agent fix loops, review-until-approved, "which approach?" questions, workers committing), fleet wins. Workers use the skill as a rubric, not as a process.

Token note: planners that put complete code in the plan (superpowers' `writing-plans` does) make the architect write the code. Workers then just copy it in and test it. Quality goes up, and so does the expensive model's output. That's your call.

## Where the tokens actually go

- **Cold starts and exploration.** Each subagent starts blank, so per-task briefs name the files and entry points. That way workers don't grep the whole repo.
- **Orchestrator context.** Workers reply in ≤5 lines and reviewers reply with one line. Briefs, findings and test logs live in files, so the expensive model never reads code unless something conflicts.
- **Duplicate test runs.** The full verify runs once per phase, by the architect, not once per worker.
- **Redos.** A vague brief costs a whole extra group. The bar is that a cold agent can finish its task from its brief alone.
- **Loops and lost progress.** Every retry is capped, and results are recorded in `## Status`. After compaction, the run resumes instead of redoing finished tasks.

## Limits

- **Needs subagents with fresh context.** Without them, one agent plays every role in sequence. You lose context isolation and reviewer independence, which is most of the value. In that case, hand the plan to an inline executor skill (e.g. `executing-plans`) instead.
- **Needs a verify command.** Without build or tests, the reviewer is just another LLM opinion.
- **Codex needs a restart** after the init before the new agents can be spawned, because it only reads agent files at session start. Claude Code and OpenCode pick them up live.

## Updating

- Installer: re-run the same command. It shows `from X → Y`. Links and the init's agent files are untouched.
- Claude Code plugin: update through the `/plugin` menu in Claude Code.
- Symlink installs from a clone: `git pull`.

## Repository layout

| Path | Contents |
| --- | --- |
| `skills/fleet/` | The skill: `SKILL.md`, `init.md`, `agents/openai.yaml` |
| `.claude-plugin/` | Claude Code plugin and marketplace manifests |
| `.codex-plugin/` | Codex plugin manifest |
| `.agents/plugins/` | Agents marketplace manifest |
| `install/install.sh` | The interactive installer and updater |
| `scripts/` | Release packaging and version bump |
| `tests/` | Installer and packaging tests |

## Contributing

See [CONTRIBUTING.md](./CONTRIBUTING.md) and [AGENTS.md](./AGENTS.md).

## License

MIT. See [LICENSE](./LICENSE).
