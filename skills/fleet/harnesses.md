# Harness guide

Read only the section for your harness. Unless a section says otherwise, each agent is one Markdown file named `<name>.md`, with the agent body from `init.md` below this frontmatter:
```
---
name: <name>
description: Fleet worker tier. Spawn only when the fleet skill says so.
model: <model>
---
```
"Rules" is the user-level instructions file for the `fleet:` line. Where no command lists the models, ask the user to read them off the model picker. Never guess a model ID.

## Antigravity
- Agents: `~/.gemini/config/agents/` (project: `.agents/agents/`). Add `mainAgent: false`.
- Models: tiers only, `flash` or `pro`. Propose worker `flash`, checker `pro`. No effort setting.
- Rules: `~/.gemini/AGENTS.md`. Call with `/fleet`. Start a new conversation after the init.

## Kimi Code
- Agents: `~/.kimi-code/agents/` (project: `.kimi-code/agents/`; `KIMI_CODE_HOME` moves the first). Leave `model` out, it is ignored. Start the body with `${base_prompt}` on its own line, or the agent loses the project's instructions. End it with `Your last message is the complete result for the caller.`
- Models: aliases under `[models]` in `~/.kimi-code/config.toml`. They are bound in the same file through the subagent pool. `effort` is optional and must be in that model's `support_efforts`:
  ```
  [secondary_model]
  follow_main = true
  rule = "fleet-worker and fleet-checker always use the model whose description names them. Other subagents use inherit unless told otherwise."

  [secondary_model.models]
  "<worker alias>" = { description = "fleet-worker", effort = "low" }
  "<checker alias>" = { description = "fleet-checker" }
  ```
- The pool applies to every subagent in Kimi, so show the user this change before writing it. Merge with an existing pool, never replace it. Pass the matching alias as `model` on every spawn.
- Rules: `~/.kimi-code/AGENTS.md`. Call with `/skill:fleet`. Start a new session after the init.

## MiMo Code
- Agents: `~/.config/mimocode/agents/` (project: `.mimocode/agents/`). Replace `name` with `mode: subagent`. The filename is the agent id.
- Models: `mimo models`, written as `<provider>/<model>`. Leave effort at its default.
- Rules: `~/.config/mimocode/AGENTS.md`. If you create it, MiMo stops reading `~/.claude/CLAUDE.md`, so tell the user. Call with `/fleet`.

## DeepSeek Harness
- It has no named agents. Its `subagent` tool takes `provider`, `model` and `reasoning_effort` on each call.
- Models: call `list_subagent_models`. If it doesn't offer both picks, ask the user to open Plugins > Subagent, turn on model selection and tick both.
- Instead of agent files, write one line to `~/.dsh/AGENTS.md` (project: `AGENTS.md`; `DSH_HOME` moves the first):
  `fleet-agents: fleet-worker=<provider>/<model>#<effort> fleet-checker=<provider>/<model>#<effort>`
- Rules: that same file. Call with `/fleet`. It is a developer preview, so if a tool or field differs, follow what you see and tell the user.

## Cursor
- Agents: `~/.cursor/agents/` for the desktop app. The `cursor-agent` CLI only reads the project's `.cursor/agents/`.
- Models: exact IDs from the model picker. Effort goes in brackets where the model has it: `<model>[effort=low]`.
- Cursor also loads `~/.claude/agents/`. Fleet agents found there are Claude Code's, so write Cursor's own, which win.
- Rules: no user-level file. Use the project's `AGENTS.md`, or have the user add the line to their User Rules. Call with `/fleet`.

## Grok Build
- Agents: `~/.grok/agents/` (project: `.grok/agents/`), without `model`. Bind the models in `~/.grok/config.toml`:
  ```
  [subagents.models]
  fleet-worker = "<model>"
  fleet-checker = "<model>"
  ```
- Models: `grok models`. No effort setting.
- It can also load Claude Code's agents from `~/.claude/agents/`. Those don't count, write Grok's own.
- Rules: `~/.grok/AGENTS.md`. Call with `/fleet`. This covers the terminal; the desktop app follows the Cursor section.

## Copilot CLI
- Agents: `~/.copilot/agents/<name>.agent.md` (project: `.github/agents/`). User-level files win over project ones. Add:
  ```
  modelPolicy: required
  reasoningEffort: low
  include-custom-instructions: true
  ```
- Models: from `/model`. If the session model is Auto, subagents ignore their own model, so tell the user to pick a fixed one.
- Parallel agents are capped by plan (2 on Free, 4 on Pro).
- Rules: `~/.copilot/copilot-instructions.md`. Call with `/fleet`. Restart after the init.

## Qwen Code
- Agents: `~/.qwen/agents/` (project: `.qwen/agents/`).
- Models: `<model>` or `<authType>:<model>`, from `/model`. No effort setting.
- Rules: `~/.qwen/QWEN.md`. Call with `/fleet`.

## Factory Droid
- Agents: `~/.factory/droids/` (project: `.factory/droids/`). Add `reasoningEffort: low` if the model supports it.
- Models: `droid exec --help` lists them.
- Rules: `~/.factory/AGENTS.md`. Call with `/fleet`.

## Kilo Code
- Agents: `~/.config/kilo/agents/` (project: `.kilo/agents/`). Replace `name` with `mode: subagent`. The filename is the agent id.
- Models: `kilo models`, written as `<provider>/<model>`. Leave effort at its default.
- Rules: `~/.config/kilo/AGENTS.md`. Call with `/fleet`.

## Kiro
- Agents: `~/.kiro/agents/` (project: `.kiro/agents/`). Add `tools: ["*"]`.
- Models: exact IDs from `/model`. A wrong one makes the spawn fail.
- Rules: `~/.kiro/steering/fleet.md`. Call with `/fleet`. The CLI needs 3.7.1 or later to see `~/.agents/skills`.

## Auggie
- Agents: `~/.augment/agents/` (project: `.augment/agents/`). Add `thinking: low` if the model supports it.
- Models: `auggie model list`.
- Rules: `~/.augment/rules/fleet.md`. Call with `/skill:fleet`.

## Anything else
Find out how it defines named subagents with a pinned model and create the same two. If it has no agent files but takes a model on each spawn, use the `fleet-agents:` line from the DeepSeek section in the instructions file it loads. If it has no subagents, or they always run on the session model, tell the user fleet can't run there.
