# Project Agent Rules (`AGENTS.md`)

> Single source of truth for AI coding agents working in **[PROJECT_NAME]**.
> General starter template — fill in project-specific stack, architecture, and commands inside `.agent/`.

---

## 1. Source of Truth Priority
When instructions or files conflict, resolve in this order:
1. Explicit instruction in the current user prompt / ticket
2. Project specs or design docs (if present in the repository)
3. This `AGENTS.md` and `.agent/*`
4. Existing code, tests, and configuration

---

## 2. Token-Aware Pre-Flight Order
Do **not** read every doc blindly on every prompt. Load context proportionally:

1. **Always (every task):**
   - Inspect `git status` first so you never overwrite uncommitted user work.
   - Check `.agent/memory/decisions.md` for settled rules and gotchas before changing patterns.
2. **When running commands, tests, or builds:**
   - Read `.agent/instructions/runbook.md` and run checks matching your changes.
3. **When touching secrets, access control, untrusted inputs, or destructive actions:**
   - Read `.agent/instructions/security.md` first.
4. **When creating new modules or changing cross-module boundaries:**
   - Read `.agent/instructions/architecture.md` first.
5. **For medium/large features or unfamiliar codebase areas:**
   - Read `.agent/instructions/working-method.md` and `.agent/memory/preferences.md`, plus only the relevant project docs.

---

## 3. Core Guardrails
- **Approval Gates (STOP and ask before changing):**
  - Access control, authentication, or permission boundaries
  - Destructive data/environment operations or irreversible state changes
  - Breaking changes to public interfaces or shared contracts
- **Verification Gate:** Never report a task done without running the relevant checks from `.agent/instructions/runbook.md` after your final edit and observing real passing output.
- **Record Keeping:**
  - If a task establishes a new project-wide decision or uncovers a gotcha, append one concise dated entry to `.agent/memory/decisions.md`.
  - `[Optional: add project-specific boundary or changelog rules here]`
