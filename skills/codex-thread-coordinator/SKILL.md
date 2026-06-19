---
name: codex-thread-coordinator
description: Use when Codex App work must coordinate long-running objectives, multiple user-visible Codex threads, worker subagents, recursive delegation, durable task ledgers, context-compaction recovery, parallel audits, or delegated work with ownership, verification, stop conditions, and slot cleanup.
---

# Codex Thread Coordinator

## Overview

Coordinate Codex App work without letting context compaction erase the plan. Keep global rules thin: this skill owns the detailed workflow for multi-thread, multi-agent, long-running, or delegation-heavy tasks.

## Mandatory Long-Run Preflight

On the first assistant turn for any task matching this skill, activate coordinator mode without waiting for the user to remind you. Before implementation, dispatch, visible-thread creation, or status claims, define or recover the coordination contract and durable ledger state.

This gate applies to long-running work, multi-step fixes, `/goal` objectives, repeated-debugging complaints, handoffs, context-compaction recovery, multi-window work, worker subagents, recursive delegation, and parallel audits.

Required preflight:

1. Confirm the current working path and project root when repo work is involved.
2. Read the nearest applicable `AGENTS.md` or equivalent project instruction file.
3. Read `docs/context/index.md` when the project provides one.
4. Read the existing ledger when it exists, preferring `docs/agent-tasks/current.md` or the task-specific ledger named by the project.
5. If no ledger exists and file edits are allowed, create a minimal ledger before continuing.
6. If durable ledger writes are required but file edits are forbidden, use only an in-response ephemeral ledger for the current turn, mark `durable_ledger: unavailable_file_edits_forbidden`, and do not dispatch long-lived workers or visible threads that require durable recovery.
7. Write or report Checkpoint 0 with objective, done definition, scope, non-scope, verification ladder, current phase, next action, and what cannot be claimed yet.

A long-running task without a durable ledger is not resumable. Do not continue as if prior chat context is reliable. If the ledger cannot be read or written and durable recovery is necessary, stop as `NEEDS_CONTEXT` or `BLOCKED` and ask for the narrow permission or missing context required to create it.

## Hard Boundaries

- Use only for Codex App coordination. Do not depend on tmux, WSL, CAO, external multiplexers, or non-Codex UI assumptions.
- Default to one main coordinator thread. Create user-visible Codex threads only when the user explicitly asks for work windows, or when a long-lived independent workstream must be trackable and handoffable.
- Prefer subagents or the main thread unless a visible thread has clear user-facing value: direct user continuation, long-lived independent ownership, external waiting state, or explicit user request after the tradeoff is stated. When uncertain, do not create a visible thread.
- If the user asks for multiple visible Codex threads but the task is short or coordination cost exceeds work value, state that tradeoff and keep the work in the main thread unless the user explicitly confirms separate visible windows after the tradeoff.
- Use subagents for bounded parallel research, audits, reviews, tests, or disjoint edits under the same objective.
- Treat `worker-only` as a hard prohibition on further delegation.
- Allow child coordinators only when the prompt explicitly says `child coordinator authorized` and provides `depth_remaining` plus `max_descendants`.
- Never delegate decisions involving secrets, push/release/tag/deploy, destructive deletion, system permission changes,真人操作, or high-risk runtime behavior.

## Coordination Contract

Before dispatching or creating threads, define:

- `objective`: one concrete outcome.
- `done_definition`: what true completion means for the user.
- `scope`: allowed files, domains, and operations.
- `non_scope`: what must not be changed.
- `verification_ladder`: smallest useful checks through final realistic validation.
- `blocking_conditions`: external states that stop local progress.
- `ledger_path`: where task state and checkpoints are written.

For repo work, prefer `docs/agent-tasks/<date>-<slug>.md` or an existing task file. For projectless work, keep the ledger short and local to the relevant workspace.

## Thread vs Subagent

| Need | Use | Notes |
| --- | --- | --- |
| Fast independent read-only checks | Subagents | Best for audits, source searches, alternate reviews. |
| Disjoint implementation slices | Subagents | Only with non-overlapping write ownership. |
| Long-lived visible workstream | New Codex thread | Record thread id, purpose, owner, stop condition. |
| User may directly continue the work | New Codex thread | Include self-contained handoff. |
| Single root-cause debug path | Main thread | Parallelism usually adds noise. |
| Small task | Main thread | Coordination cost should not exceed work cost. |

## Ledger Rules

No durable ledger, no long-running continuation. Update the ledger before dispatch and after every meaningful result. Recovery after compaction starts by reading the ledger, then the task contract, then the newest checkpoint. After recovery, reconcile `running`, `stale`, and closed agents or threads before any new dispatch.

When recovering from a ledger, extract checkpoints by heading boundaries, not by file tail. If the ledger contains `## Current Checkpoint`, treat that section as authoritative: read from the `## Current Checkpoint` heading until the next level-2 heading (`^## `), then use the first checkpoint bullet or checkpoint block in that section as the newest checkpoint. Do not use `Get-Content -Tail N`, `tail -n`, or the bottom of the file as a shortcut for recovery; newest-first ledgers can place the newest checkpoint near the top, so tail reads may skip the active state and recover stale history.

If the ledger does not contain `## Current Checkpoint`, use an explicit `latest_checkpoint`, `latest_checkpoint_id`, timestamp, checkpoint number, or declared ledger ordering. Only use the bottom of the file after boundary extraction proves the ledger is append-only oldest-first. If the newest checkpoint cannot be identified unambiguously, stop as `NEEDS_CONTEXT` instead of continuing from guessed state.

Use [references/ledger-template.md](references/ledger-template.md) when a durable table or JSONL schema is needed.

Minimum fields:

- `task_id`
- `parent_id`
- `thread_id`
- `agent_id`
- `status`: `pending`, `running`, `completed`, `blocked`, `failed`, `cancelled`, or `stale`
- `role`: `main`, `worker-only`, or `child-coordinator`
- `scope`
- `read_ownership`
- `write_ownership`
- `delegation_allowed`
- `depth_remaining`
- `max_descendants`
- `attempt_no`
- `verification_required`
- `verification_evidence`
- `blocking_reason`
- `result_summary`
- `updated_at`

At minimum, update `latest_checkpoint`, `current_phase`, `next_action`, and `do_not_claim_yet` after each meaningful step. Also checkpoint before handoff, after tests, after blockers, before retries, after retries, before final response, and whenever the user changes direction.

Only the coordinator may update a shared ledger unless ledger write ownership is explicitly delegated. Workers report proposed ledger updates in their final response instead of editing the shared ledger by default.

## Dispatch Rules

Dispatch only when all are true:

1. At least two child tasks are independently useful.
2. No child depends on another unfinished child result.
3. Write ownership is disjoint, or the tasks are read-only.
4. Each child has its own done definition and verification.
5. The coordinator can integrate and verify the combined outcome.

If write ownership may overlap but is not proven disjoint, do not dispatch write-capable workers in parallel. First run read-only scoping tasks or serialize the risky tasks in the main coordinator. Record unresolved overlap as an open conflict in the ledger.

Write ownership must be path-specific. Unknown, broad, or implicit ownership counts as overlapping. Shared runtime state also counts as overlapping unless the worker is read-only.

Defaults unless the task contract says otherwise:

- `concurrency_limit`: 3 running subagents
- `depth_limit`: 2 coordinator levels
- `dispatch_limit`: 12 total dispatches per objective
- `max_attempts`: initial dispatch plus 2 revised retries

When retrying a task, change at least one of: context, scope, model, verification method, or task decomposition.

## Prompt Contract

Every delegated prompt includes:

- `worker-only` or `child coordinator authorized`
- `depth_remaining` and `max_descendants` when child coordination is authorized
- Objective and done definition
- Scope and ownership
- Required context
- Forbidden actions
- Verification requirements
- Stop conditions
- Report format: `DONE`, `DONE_WITH_CONCERNS`, `BLOCKED`, or `NEEDS_CONTEXT`
- Whether file edits are allowed, and exactly where

Every delegated prompt also includes `ledger_path`, `checkpoint_required`, `parent_checkpoint_id`, `do_not_claim_yet`, and `report_evidence_required`. The prompt must say whether the worker may edit the ledger. If not, the worker reports ledger-ready updates for the coordinator to integrate.

Do not rely on inherited conversation context. Make prompts self-contained.

A `worker-only` agent that discovers additional independent work must not dispatch it or create threads. It reports proposed child tasks, ownership, risks, and verification suggestions to the parent as `DONE_WITH_CONCERNS` or `NEEDS_CONTEXT`.

## Polling and Slot Cleanup

- Before and after polling, sync `pending`, `running`, `completed`, `blocked`, `failed`, `cancelled`, and `stale` states into the ledger.
- Maintain `pending`, `running`, `completed`, and `blocked` in the ledger.
- When an agent reaches a terminal state, record its report before integration.
- Close completed or blocked subagents promptly so they stop consuming slots.
- If tool state and ledger state disagree, write a reconciliation checkpoint before new work.
- If slot counts, running state, or descendant cleanup disagree, stop dispatching new work and report a slot leak.

## Integration and Verification

The coordinator owns correctness.

- Do not treat subagent `DONE` as objective completion.
- Check completed reports for overlap, contradiction, missing evidence, and unverified claims.
- If a child reports `DONE` without required verification evidence, do not mark it completed for integration. Mark it `blocked` with `blocking_reason: missing verification evidence`, or retry with a revised verification-focused prompt.
- Resolve conflicts in the main thread before more dispatch.
- Run the most relevant fresh verification before claiming completion.
- Do not claim "complete", "fixed", "usable", "stable", or "tests passed" until ledger evidence, fresh verification, and final review all support that claim.
- A final `DONE` is allowed only when every done definition item has fresh verification evidence or an explicitly accepted external blocker. If required evidence is missing, use `DONE_WITH_CONCERNS` or `BLOCKED`, and list exactly what cannot be claimed.
- Final review must cover requirements, evidence, child-agent conflicts, remaining risk, and what cannot be claimed.

## Stop Conditions

Stop dispatching when any condition is met:

- `pending` and `running` are empty.
- A real external blocker appears: secrets, live credentials,真人操作, unavailable capture, long soak, approval-only high-risk runtime action, push/release/deploy/tag.
- The same task reaches its retry limit.
- The same error or review rejection appears 3 consecutive times.
- Two checkpoints produce no new evidence, files, decisions, or validation.
- Running tasks overlap write ownership or shared runtime state.
- Concurrency, depth, dispatch, token, cost, or wall-clock budget is reached.

## Compaction Recovery Procedure

After any resume, interruption, side conversation boundary, or context compaction:

1. Read the ledger.
2. Read the task contract.
3. Extract the newest checkpoint by section boundary. Prefer `## Current Checkpoint`; read from that heading to the next `^## ` heading and use the first checkpoint bullet or checkpoint block inside it. If there is no `## Current Checkpoint`, use explicit `latest_checkpoint`, timestamp, checkpoint number, or declared ledger ordering. Never infer the newest checkpoint from `Get-Content -Tail N`, `tail -n`, or the bottom of the file unless boundary extraction has already proven the ledger is oldest-first.
4. Read the newest user instruction.
5. Rebuild pending, running, completed, blocked, and stale state.
6. Mark stale workers or visible threads before dispatching new work.
7. Record a recovery checkpoint.

If the ledger, checkpoint, and newest user instruction conflict, the newest user instruction wins. Record the conflict before continuing. Until recovery is complete, do not dispatch, edit files, or claim status continuity.

## Common Failures

| Failure | Prevention |
| --- | --- |
| Context compaction loses the plan | Ledger first, checkpoint after meaningful steps, recovery reads files before acting. |
| Duplicate subagents do the same work | Assign unique scopes and ownership before dispatch. |
| Same-file races | Write ownership is exclusive by default. |
| Child coordinator spirals | Default `worker-only`; explicit depth and descendant limits only. |
| User sidebar pollution | Visible threads require user intent or long-lived handoff value. |
| Unverified completion | Objective completes only after coordinator integration and fresh verification. |
| Stale running agent | Mark `stale`, stop new dispatch if slots cannot be reconciled. |
| Tail-read recovers stale checkpoint | Extract `## Current Checkpoint` by section boundary; never use file tail as the recovery source for newest-first ledgers. |

## Final Report Shape

Report in this order:

- Completed work
- Verification evidence
- Threads/subagents used and closed
- Files changed
- Blockers or skipped items
- Remaining risk
- What cannot be claimed
