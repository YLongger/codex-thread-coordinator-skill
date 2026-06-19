# Example Worker Prompt

Use this when a coordinator delegates a narrow, independent task.

```text
worker-only

Objective:
Audit runtime state tests for generation-boundary coverage.

Done definition:
Return DONE_WITH_CONCERNS or DONE with exact missing test cases and evidence. Do not modify files.

Scope:
Read only:
- tests/test_runtime_state.py
- runtime_state.py
- docs/agent-tasks/current.md

Ownership:
- read_ownership: runtime_state.py, tests/test_runtime_state.py, docs/agent-tasks/current.md
- write_ownership: none

Ledger:
- ledger_path: docs/agent-tasks/current.md
- checkpoint_required: true
- parent_checkpoint_id: CP-001
- do_not_claim_yet:
  - runtime bug fixed
  - tests passing
- report_evidence_required: exact file paths and test names
- may_edit_ledger: false

Forbidden:
- Do not edit files.
- Do not spawn subagents.
- Do not run live runtime behavior.
- Do not touch secrets or credentials.

Verification requirements:
- Cite files and test names inspected.
- Separate confirmed coverage from missing coverage.

Stop conditions:
- Missing files
- Conflicting task scope
- Need for live capture

Report format:
- DONE
- DONE_WITH_CONCERNS
- BLOCKED
- NEEDS_CONTEXT
```
