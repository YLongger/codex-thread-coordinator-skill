# Example: Compaction Recovery Checklist

When a Codex thread resumes after context compaction, interruption, or handoff, the coordinator should not continue from memory.

## Recovery Steps

1. Read the nearest applicable `AGENTS.md`.
2. Read `docs/context/index.md` if it exists.
3. Read `docs/agent-tasks/current.md` or the task-specific ledger.
4. Read the newest checkpoint.
5. Read the newest user instruction in the current thread.
6. Reconcile `pending`, `running`, `completed`, `blocked`, and `stale` workers.
7. Record a recovery checkpoint.
8. Continue only after conflicts are recorded.

## Recovery Checkpoint Example

```markdown
## Checkpoint CP-RECOVERY-001 - 2026-06-19T18:00:00+08:00

- Current state:
  - Recovered after context compaction.
- Newly completed:
  - Read ledger and latest checkpoint.
  - Reconciled worker state.
- Files changed since last checkpoint:
  - docs/agent-tasks/current.md
- Evidence:
  - Latest checkpoint: CP-003
  - Newest user instruction: continue P0 only
- Verification performed:
  - none, recovery checkpoint only
- Open conflicts:
  - Previous plan mentioned GUI polish, latest user instruction says P0 stability first
- Blocked:
  - none
- Next dispatch:
  - no dispatch until P0 test scope is confirmed
- Claims allowed now:
  - recovery completed
- Do not claim yet:
  - implementation complete
  - tests passing
```
