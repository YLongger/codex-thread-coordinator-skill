# Example: Compaction Recovery Checklist

When a Codex thread resumes after context compaction, interruption, or handoff, the coordinator should not continue from memory.

## Recovery Steps

1. Read the nearest applicable `AGENTS.md`.
2. Read `docs/context/index.md` if it exists.
3. Read `docs/agent-tasks/current.md` or the task-specific ledger.
4. Read the fixed task contract/header fields from the ledger.
5. Extract the newest checkpoint by section semantics. Prefer `## Current Checkpoint`; read from that heading to the next `^## ` heading and use the first checkpoint bullet or block inside it.
6. Do not use `tail -n`, `Get-Content -Tail`, or "last N lines" as a proxy for recovery. Tail reads can skip the active checkpoint in newest-first ledgers.
7. Verify the extraction with checkpoint id, start/end line, or bounding section headings.
8. If needed, read the most recent 3-5 checkpoint entries using the ledger's declared ordering.
9. Read the newest user instruction in the current thread.
10. Reconcile `pending`, `running`, `completed`, `blocked`, and `stale` workers.
11. Record a recovery checkpoint.
12. Continue only after conflicts are recorded.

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
  - Extracted from: `## Current Checkpoint`, lines 42-58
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
