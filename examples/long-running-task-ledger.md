# Example Ledger: Long-Running Repo Fix

This example shows the minimum durable state a coordinator should create before continuing a long-running task.

```markdown
# Fix Runtime State Contamination

- objective_id: OBJ-20260619-runtime-state
- coordinator_thread_id: 019edbeb-2ede-7343-b8d2-8775dc01e1f1
- created_at: 2026-06-19T17:00:00+08:00
- updated_at: 2026-06-19T17:30:00+08:00
- preflight_completed_at: 2026-06-19T17:05:00+08:00
- preflight_evidence:
  - read AGENTS.md
  - read docs/context/index.md
  - recovered previous checkpoint
- last_recovery_at:
- done_definition:
  - stale runtime events cannot update GUI state
  - old send intents cannot cross generation boundaries
  - disconnect state stops revenue counters
  - tests cover generation and runtime_id gates
- scope:
  - runtime state model
  - send intent gates
  - GUI source-of-truth mapping
  - focused tests
- non_scope:
  - packet format redesign
  - live high-risk runtime behavior
  - unrelated UI styling
- verification_ladder:
  - unit tests for stale event rejection
  - unit tests for intent cancellation
  - dashboard fixture check
  - manual log timeline review
- blocking_conditions:
  - missing live capture
  - missing credentials
  - high-risk send approval required
- concurrency_limit: 3
- depth_limit: 2
- dispatch_limit: 12
- max_descendants: 0
- latest_checkpoint: CP-001
- current_phase: P0
- next_action: implement stale event gate tests
- open_conflicts:
  - none
- do_not_claim_yet:
  - live disconnect recovery is fixed
  - 100-account soak is stable
- claim_status: partial
- durable_ledger: available
- slot_reconciliation:
  - no running workers

## Task Table

| task_id | parent_id | role | status | thread_id | agent_id | read_ownership | write_ownership | attempt | depth_remaining | max_descendants | verification | updated_at |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| T-001 | root | main | running | 019edbeb-2ede-7343-b8d2-8775dc01e1f1 |  | runtime docs, tests | runtime_state.py, tests/test_runtime_state.py | 1 | 0 | 0 | pending | 2026-06-19T17:30:00+08:00 |

## Checkpoint CP-001 - 2026-06-19T17:30:00+08:00

- Current state:
  - P0 runtime boundary work is active.
- Newly completed:
  - Preflight finished.
  - Ledger created.
- Files changed since last checkpoint:
  - docs/agent-tasks/current.md
- Evidence:
  - AGENTS.md read.
  - Latest user instruction says P0 first.
- Verification performed:
  - none yet
- Open conflicts:
  - none
- Blocked:
  - live soak not available in this patch
- Next dispatch:
  - none
- Claims allowed now:
  - ledger exists
  - work is scoped
- Do not claim yet:
  - runtime bug fixed
  - tests passing
```
