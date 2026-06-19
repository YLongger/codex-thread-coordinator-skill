# Codex Thread Coordinator Ledger Template

Use this reference only when a long-running Codex App task needs durable state, cross-thread handoff, or delegated worker tracking.

## Objective Header

```markdown
# <Objective Name>

- objective_id:
- coordinator_thread_id:
- created_at:
- updated_at:
- preflight_completed_at:
- preflight_evidence:
- last_recovery_at:
- done_definition:
- scope:
- non_scope:
- verification_ladder:
- blocking_conditions:
- concurrency_limit: 3
- depth_limit: 2
- dispatch_limit: 12
- max_descendants:
- latest_checkpoint:
- current_phase:
- next_action:
- open_conflicts:
- do_not_claim_yet:
- claim_status:
- durable_ledger:
- slot_reconciliation:
```

## Task Table

```markdown
| task_id | parent_id | role | status | thread_id | agent_id | read_ownership | write_ownership | attempt | depth_remaining | max_descendants | verification | updated_at |
| --- | --- | --- | --- | --- | --- | --- | ---: | ---: | --- | --- |
| T-001 | root | worker-only | pending |  |  | docs | none | 1 | 0 | 0 | not_run | 2026-06-18T00:00:00+08:00 |
```

## JSONL Record

```json
{
  "task_id": "T-001",
  "parent_id": "root",
  "objective_id": "OBJ-20260618-example",
  "thread_id": null,
  "agent_id": null,
  "status": "pending",
  "role": "worker-only",
  "scope": "Audit the global rule boundary",
  "read_ownership": ["global-agent-rules.md"],
  "write_ownership": [],
  "exclusive_write": true,
  "delegation_allowed": false,
  "depth_remaining": 0,
  "max_descendants": 0,
  "attempt_no": 1,
  "max_attempts": 3,
  "created_at": "2026-06-18T00:00:00+08:00",
  "updated_at": "2026-06-18T00:00:00+08:00",
  "preflight_completed_at": null,
  "parent_checkpoint_id": null,
  "checkpoint_required": true,
  "required_context": ["AGENTS.md"],
  "verification_required": ["read target", "report findings"],
  "verification_performed": [],
  "verification_evidence": [],
  "verification_result": "not_run",
  "dependencies": [],
  "blocking_reason": null,
  "result_summary": null,
  "artifacts": [],
  "risk_notes": [],
  "handoff_notes": null
}
```

## Checkpoint Format

```markdown
## Checkpoint <number> - <timestamp>

- Current state:
- Newly completed:
- Files changed since last checkpoint:
- Evidence:
- Verification performed:
- Open conflicts:
- Blocked:
- Next dispatch:
- Claims allowed now:
- Do not claim yet:
```
