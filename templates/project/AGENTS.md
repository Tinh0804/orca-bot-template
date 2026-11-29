# Project Agent Rules (`AGENTS.md`)

> Single source of truth for AI coding agents working in **[PROJECT_NAME]**.
> Framework-agnostic starter template — fill in project-specific details inside `.agent/`.

---

## 1. Source of Truth Priority
When instructions or files conflict, resolve in this order:
1. Explicit instruction in the current user prompt / ticket
2. Project business specs / PRDs (`docs/business/*` or equivalent)
3. Architecture & ADRs (`docs/architecture/*`, `docs/adr/*`)
4. This `AGENTS.md` and `.agent/*`
5. Existing code, tests, schema, and runtime config

---

## 2. Token-Aware Pre-Flight Order
Do **not** read every doc blindly on every prompt. Load context proportionally:

1. **Always (every task):**
   - Inspect `git status` / working tree first so you never overwrite uncommitted user work.
   - Check `.agent/memory/decisions.md` for established project gotchas before proposing or changing patterns.
2. **When running commands, tests, builds, or migrations:**
   - Read `.agent/instructions/runbook.md` and follow the Verification Matrix for the files you changed.
3. **When touching auth, permissions, multi-tenancy, secrets, deletion, or migrations:**
   - Read `.agent/instructions/security.md` first.
4. **For medium/large features or cross-cutting changes:**
   - Read `.agent/memory/preferences.md` and scan only the relevant domain docs (`docs/business/*`, `docs/architecture/*`, `docs/adr/*`).

---

## 3. Hard Project Boundaries & Guardrails
- **Module Boundaries:** `[Describe allowed dependency directions and module boundaries here, e.g. presentation -> application -> domain <- infrastructure]`
- **Approval Gates (STOP and ask before changing):**
  - Authentication / authorization / permission boundaries
  - Destructive database migrations or data-loss operations
  - Breaking changes to public APIs or shared contracts
- **Verification Gate:** Never report a task done without running the relevant checks from `.agent/instructions/runbook.md` and observing real passing output.
- **Record Keeping:**
  - If a task establishes a new architectural decision or gotcha, append a concise dated entry to `.agent/memory/decisions.md`.
  - If behavior diverges from a spec, document the update in `docs/update/` (or your project's spec changelog).
