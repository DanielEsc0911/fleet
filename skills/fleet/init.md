# fleet init (first run in a harness, or `/fleet init` to reconfigure)

Goal: create two named subagents in this harness, `fleet-worker` and `fleet-checker`, with their models pinned in the harness's own agent files. After that, the harness applies the models itself and fleet never deals with model names.

1. **Identify the harness.** Your system prompt says which one you are. If it doesn't, ask. If it isn't Claude Code, OpenCode or Codex, read its section in `harnesses.md` next to this file: it replaces the paths, model lists and templates below. The steps stay the same.
2. **Check for existing files.** Look for both files from the templates below, at project and user level (project wins). Files another harness wrote in its own folder don't count, even if yours can load them. If both agents exist: on a first run, skip to step 6. On `/fleet init`, read their current model, effort and scope, plus the user-level `fleet:` line (step 6).
3. **Propose models.** For the worker, pick the cheapest model that is solid at coding, with low reasoning effort. For the checker, pick the strongest model available, also with low effort. Get the options from the harness:
   - Claude Code: aliases `haiku`, `sonnet`, `opus`, `fable` (they track the latest version). Default proposal: worker `sonnet` + `low`, checker `opus` + `low`.
   - OpenCode: run `opencode api model.list --param "location[directory]=$PWD" | jq -r '.data[] | select(.enabled) | "\(.providerID)/\(.id) \([.variants[]?.id] | join(","))"'`. It prints each model with its variants. Effort is set as a `#variant` suffix on the model. Only use a variant that model lists (not every model has `low`). A wrong variant makes every spawn fail with "Variant unavailable", so if the list is empty or the command fails, leave the suffix off.
   - Codex: call your `list_agent_models` tool. It lists the visible models and the efforts each one supports. If it isn't available, run `codex debug models | jq -r '.models[] | select(.visibility=="list") | .slug'`. Effort is `model_reasoning_effort` (`low`, `medium`, `high`, ...).
4. **Ask the user once.** Show both proposals and ask them to confirm or change. Also ask for the scope: user-level (default: works in every project, each person picks their own models) or project-level (committed, so the whole team shares the binding). If you can't ask because the run is non-interactive, use the proposals and say so in the report.
   Reconfiguring: in that same question, show the current values, `fleet:` line included, next to the proposals. The user can keep them, change any, or reset all (proposed models, no `fleet:` line). The scope stays unless they change it. If you can't ask, change nothing and report the current values.
5. **Write both files** from the templates for your harness. Reconfiguring: edit only the model and effort of the files in effect, and replace a checker body that still says `plan checker` with the current one. Moving from project-level to user-level means deleting the project files, or they keep winning. They may be shared with the team, so confirm first.
6. **Set backing skills (optional).** If the user wants defaults for this harness, add `fleet: planner=… builder=… reviewer=…` to its user-level instructions file: Claude Code `~/.claude/CLAUDE.md`, Codex `~/.codex/AGENTS.md`, OpenCode `~/.config/opencode/AGENTS.md`. Only name skills that are installed in this harness. Keep a single `fleet:` line: replace it to change it, delete it to reset. If a project-level `fleet:` line overrides it, say so and leave that line alone.
7. **Load the agents.** Claude Code and OpenCode pick them up within seconds. Codex only reads agent files at session start, so tell the user to restart Codex and re-run `$fleet`. If the agents still aren't spawnable on any harness, tell the user to restart and re-run the fleet command. Don't run fleet on the session model in the meantime.

## Templates

Both agents use the same bodies on every harness:
- worker: `You are a fleet worker. Do exactly the one job in your dispatch prompt and nothing else. If .fleet/plan.md exists, its contract binds you.`
- checker: `You are the fleet checker. Do exactly the one check or review in your dispatch prompt and nothing else. Never edit source. Write only the findings file your dispatch names, if any.`

Fill in `<name>`, the model and the effort for each of the two agents.

**Claude Code**: `~/.claude/agents/<name>.md` (project: `.claude/agents/`)
```
---
name: fleet-worker
description: Fleet worker tier. Spawn only when the fleet skill says so.
model: sonnet
effort: low
---
<body>
```

**OpenCode**: `~/.config/opencode/agents/<name>.md` (project: `.opencode/agents/`). The filename is the agent id. Use only these three fields: OpenCode sends unknown frontmatter fields to the model API as extra request parameters.
```
---
description: Fleet worker tier. Spawn only when the fleet skill says so.
mode: subagent
model: <provider>/<model>[#variant]
---
<body>
```

**Codex**: `~/.codex/agents/<name>.toml` (project: `.codex/agents/`, only read when the project is trusted)
```
name = "fleet-worker"
description = "Fleet worker tier. Spawn only when the fleet skill says so."
model = "<model>"
model_reasoning_effort = "low"
developer_instructions = """<body>"""
```

**Any other harness**: see `harnesses.md`.
