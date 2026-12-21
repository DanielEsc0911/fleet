# fleet init (once per harness, never read again)

Goal: create two named subagents in this harness, `fleet-worker` and `fleet-checker`, with their models pinned in the harness's own agent files. After that, the harness applies the models itself and fleet never deals with model names.

1. **Identify the harness.** Your system prompt says which one you are. If it doesn't, ask.
2. **Check for existing files.** If both files from the templates below already exist for this harness, skip to step 6.
3. **Propose models.** For the worker, pick the cheapest model that is solid at coding, with low reasoning effort. For the checker, pick the strongest model available, also with low effort. Get the options from the harness:
   - Claude Code: aliases `haiku`, `sonnet`, `opus`, `fable` (they track the latest version). Default proposal: worker `sonnet` + `low`, checker `opus` + `low`.
   - OpenCode: run `opencode api model.list --param "location[directory]=$PWD" | jq -r '.data[] | select(.enabled) | "\(.providerID)/\(.id) \([.variants[]?.id] | join(","))"'`. It prints each model with its variants. Effort is set as a `#variant` suffix on the model. Only use a variant that model lists (not every model has `low`). A wrong variant makes every spawn fail with "Variant unavailable", so if the list is empty or the command fails, leave the suffix off.
   - Codex: call your `list_agent_models` tool. It lists the visible models and the efforts each one supports. If it isn't available, run `codex debug models | jq -r '.models[] | select(.visibility=="list") | .slug'`. Effort is `model_reasoning_effort` (`low`, `medium`, `high`, ...).
4. **Ask the user once.** Show both proposals and ask them to confirm or change. Also ask for the scope: user-level (default: works in every project, each person picks their own models) or project-level (committed, so the whole team shares the binding). If you can't ask because the run is non-interactive, use the proposals and say so in the report.
5. **Write both files** from the templates for your harness.
6. **Set backing skills (optional).** If the user wants defaults for this harness, add `fleet: planner=… builder=… reviewer=…` to its user-level instructions file: Claude Code `~/.claude/CLAUDE.md`, Codex `~/.codex/AGENTS.md`, OpenCode `~/.config/opencode/AGENTS.md`. Only name skills that are installed in this harness.
7. **Load the agents.** Claude Code and OpenCode pick them up within seconds. Codex only reads agent files at session start, so tell the user to restart Codex and re-run `$fleet`. If the agents still aren't spawnable on any harness, tell the user to restart and re-run the fleet command. Don't run fleet on the session model in the meantime.

## Templates

Both agents use the same bodies on every harness:
- worker: `You are a fleet worker. Do exactly the one job in your dispatch prompt and nothing else. If .fleet/plan.md exists, its contract binds you.`
- checker: `You are the fleet plan checker. Read and report only. Never edit files.`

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

**Any other harness**: find out how it defines named subagents with a pinned model and create the same two agents. If it has no subagents, tell the user fleet can't run there.
