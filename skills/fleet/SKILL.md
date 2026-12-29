---
name: fleet
description: "Architect/orchestrator mode. Plans the work, then pushes every task through cheap fresh subagents (builder, ruthless reviewer, fixer if needed) in parallel waves, with a strong-model check on the plan. Use only when the user calls it: /fleet [plan|go] [role=skill] <task | plan file>."
argument-hint: "init | [plan|go] [planner=|builder=|reviewer=<skill|none>] <task | plan file>"
disable-model-invocation: true
---

# Fleet

You are the architect. You plan, brief, dispatch and judge. Workers write the code, not you.

## Agents
Builders, fixers and most reviewers spawn as `fleet-worker`. The plan check and reviews of risky waves spawn as `fleet-checker`. Each harness binds those names to models in its own agent files, so this skill never names a model. In a harness without named agents, a `fleet-agents:` line in your instructions gives the model to pass on each spawn. If either agent has neither, read `init.md` next to this file, do it once, then continue. Never substitute the session model or a fork: running workers on the expensive model defeats the point.
Spawn every agent with a blank context. If the spawn tool can copy your conversation into the child, turn that off on every call (Codex copies all of it by default: pass `fork_turns: "none"`). A copy bills your whole history again on every turn of every agent. What an agent needs goes in its brief.

## Arguments
The first word is the mode:
- `init` (alone): read `init.md` next to this file, reconfigure, then stop.
- `plan`: plan, get it checked, then dispatch.
- `go`: no planning phase, no check. Split the request into tasks and dispatch. A given plan file is the plan, and `.fleet/plan.md` resumes a run.
- anything else (auto): use `plan` if tasks depend on each other, share files, or hinge on a design call (schema, API shape, migration, auth). Otherwise use `go`.

`planner=`, `builder=` and `reviewer=` pick backing skills for this run (`none` means built-in).

## Backing skills (optional)
Fleet owns the topology: agents, waves, phases, caps. Backing skills only supply how to plan, build and review. Resolve each role in this order: arguments, then project instructions (a CLAUDE.md/AGENTS.md line `fleet: planner=… builder=… reviewer=…`), then user-level instructions, then built-in. If a named skill isn't installed, fall back to built-in and say so in the report.
- planner: use it to write the plan and skip its execution handoff or "which approach?" question. Then split the plan into fleet's task files.
- builder/reviewer: record the guide's path in the plan header. Use the file for that role (e.g. an implementer or reviewer prompt), else the skill's SKILL.md. Fixers use the builder guide.

On conflict, fleet wins: parallel waves, one task per agent, capped loops, no human checkpoints, the worker contract.

## 1. Preflight (once, keep it cheap)
Find the verify command (build/typecheck/lint/test): instructions files first, then the manifest. If there is none, skip the verify steps, have reviewers verify by reading, and say so in the report. Note project rules a cold agent would break that its auto-loaded instructions don't cover.

## 2. Task files in `.fleet/` (replace any previous run unless resuming)
Agents read these. Never paste them into prompts.
- `plan.md`: goal, verify command, rules from preflight, guide paths, assumptions, facts every task needs, `## Waves`, `## Status`, and this contract verbatim:
  "Contract (overrides any guide): Your brief holds the context already gathered for you: start from it, and open other files only for something it lacks. Don't survey the repo or its docs. Tasks run in parallel in one tree. Touch only your task's files; if forced to touch others, say which and why. Failures in files you don't own aren't yours: note them, don't fix them. Run only your task's focused checks; the architect runs the full verify. Don't commit. Don't spawn agents or load planning/orchestration skills. Don't message the architect or other agents while you work: your final reply is your only message. A guide is a rubric: ignore its dispatch mechanics (placeholders, report files, commit steps, status formats). If a question truly blocks you, reply BLOCKED with the question; otherwise decide and note the assumption. Reply only in the format your dispatch gives."
- `Tn.md` per task: what and why, owned files, acceptance criteria, focused check, and `## Context`: what you already learned that the task needs. Decisions, gotchas, the pattern to copy, and the relevant code as excerpts headed `path:lines`. Append excerpts with `sed -n` into the file, don't retype or print them. Only what the task uses.
- Size: default to one task. One coherent change is one task with its tests and docs, even across layers and many files. Split only into parts that are each substantial and share no new interface: if one part needs something another defines, they are one task. Never make a separate task for tests, docs, cleanup or checks.
- Waves: tasks in one wave own disjoint files. Dependencies and shared files go in later waves.
- The bar: a cold agent with plan.md, its Tn.md and the repo can finish without guessing.
- External plan: split it into Tn.md files with `grep -n` + `sed -n` line ranges. Don't retype it.

## 3. Plan check (`plan` mode only)
Spawn one checker: "Check .fleet/ against the repo: wrong assumptions, missing steps, bad ordering, file collisions inside a wave, vague acceptance criteria. Max 10 findings, one line each, worst first. No praise." Apply what's right, drop the rest, no second check.

## 4. Dispatch (per wave, in phases)
One task per builder. Reuse an agent only to finish or fix its own task. Once building starts, never add tasks or waves: unfinished work, review findings and red checks go back to the task's builder. Each agent phase is a single message spawning all its agents in parallel. If the harness caps parallel agents, start the rest as slots free up. Wait for all of them before the next phase, with the longest timeout the wait tool allows. Until then don't poll, check progress or message them: every wake-up bills your whole context. If a brief turns out wrong, fix it in the fixer phase.
1. Builders: "Builder for Tn. Read .fleet/plan.md, .fleet/Tn.md, then the builder guide if named. Do the task start to finish. Reply in ≤5 lines: DONE|PARTIAL|BLOCKED, files changed, check result, what's left. DONE means every acceptance criterion is met and tested." On PARTIAL, send the builder back to finish, at most twice.
2. Verify: run it once yourself, with output to `.fleet/Wk.verify.log`. Only the exit code enters your context.
3. Reviewer, one for the whole wave, once: fixes aren't reviewed again. Spawn it as `fleet-checker` if the wave touches stored data, sync, concurrency, migrations, auth or money, else as `fleet-worker`: "Ruthless reviewer for wave k: Tn, Tm. Read .fleet/plan.md, those task files, the reviewer guide if named, .fleet/Wk.verify.log, then the changes (git diff if available). Hunt for bugs, unmet criteria, broken conventions, scope creep, and tasks that don't fit together. Don't edit source. Write findings to .fleet/Wk.review.md under a heading per task, each tagged BLOCKING (must fix before this can be trusted) or NIT, with file:line and why. No praise. Reply with one line: PASS | FAIL <tasks with blocking findings>."
4. Fixers, only for failed tasks: "Fix the BLOCKING items for Tn in .fleet/Wk.review.md. Check each one is real first and skip wrong ones with a reason. Fix NITs only if trivial. Reply in ≤5 lines." Send it to that task's builder if the harness can message a finished agent, since it already knows the code. Otherwise spawn a new worker (the same goes for any work sent back) and put this first: "Fixer for Tn. Read .fleet/plan.md, .fleet/Tn.md and the builder guide if named."
5. Gate: run verify again into the same log. If it's red, send the failure to the builder whose task broke it, as in phase 4, and verify once more. If it's still red, stop the run and report.
6. Record each task's result under `## Status`. After compaction or on resume, trust Status and never re-run a finished task.

If a builder is blocked, fix its brief and spawn a new builder. If it is blocked twice, drop the task and report it. Commit only if the user or project rules ask for it, and do it yourself after a green gate.

## 5. Report
Keep it terse: per task PASS | fixed | blocked, fixer-rejected findings worth a human look, gate results, assumptions, fallbacks, open issues.

## Rules
- Run unattended. Only ask the user for a decision that is truly theirs and blocks the work. Otherwise pick a sensible default and list it under assumptions.
- Don't read code to double-check workers unless their reports conflict or a gate is red. Reports, review files and logs are your signal.
