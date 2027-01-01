# [TASK-ID]: [Concise Task Title]

> Self-contained, framework-agnostic worker spec for `orca orchestration worker-start --spec-file` and `Backlog.md`.

## 1. Metadata
- **Task ID:** `[TASK-xxx]`
- **Priority / Type:** `[High | Medium | Low]` · `[feature | bug | refactor | chore]`
- **Dependencies:** `Blocked by: [None | TASK-xxx]` · `Blocks: [None | TASK-yyy]`
- **Target Repo / Base Branch:** `[repo-name]` · `[main | develop]`
- **Working Branch:** `[feat/<short-name> | fix/<short-name>]`

## 2. Objective & Context
- **Problem / Why:** `[1–2 sentences describing what is broken or missing and why this change matters.]`
- **Desired Outcome:** `[Concrete observable behavior after completion.]`
- **Source References:** `[Spec doc / NotebookLM domain / ADR / related issue or PR links]`

## 3. Scope & Guardrails
- **Follow Repo Rules:** Read `AGENTS.md` and relevant `.agent/*` files in the target repository before editing.
- **Likely Files to Create / Modify:**
  - `[path/to/file]` — `[brief purpose]`
  - `[path/to/test]` — `[test coverage]`
- **Out of Bounds (Do NOT Modify):**
  - `[path/to/protected-area]` — `[reason]`
- **Constraints / Approval Gates:** `[Auth, destructive migration, breaking contract, or performance constraints]`

## 4. Acceptance Criteria (Testable)
- [ ] `[AC 1: Concrete, verifiable behavior]`
- [ ] `[AC 2: Edge case or error-handling requirement]`
- [ ] `[AC 3: No regression in existing behavior / contracts]`

## 5. Verification Commands (From Repo `.agent/instructions/runbook.md`)
Run all matching checks **after the final edit** and report real observed output:
```bash
# [Replace with exact repo commands: lint, typecheck, unit/integration tests, build]
```

## 6. Risk & Delivery Instructions
- **Risk Level:** `[Two-Way Door (easy revert) | One-Way Door (schema/data/public API impact)]`
- **Rollback Plan:** `[e.g., git revert <commit>]`
- **Delivery:** `[Commit on working branch / open PR / report evidence back to coordinator; do NOT merge unless explicitly authorized.]`
