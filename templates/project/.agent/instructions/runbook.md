# Runbook & Verification

> Standard commands and verification rules for **[PROJECT_NAME]**.
> Fill in the exact commands used by this repository.

---

## 1. Project Commands (Customize per Project)
```bash
# Setup / Install dependencies
# [Fill in command]

# Run locally / Dev mode
# [Fill in command]

# Format / Lint / Static analysis
# [Fill in command]

# Typecheck (if applicable)
# [Fill in command]

# Test suite
# [Fill in command]

# Build / Package
# [Fill in command]
```

---

## 2. Verification Rules
- **Run what matches your change:** Always verify code edits with the relevant checks (lint, typecheck, tests, build) before marking work complete.
- **Re-run after the final edit:** Any change made after running checks invalidates previous results.
- **Report real output only:** State the exact commands run and observed pass/fail counts; note clearly if a run was filtered or mocked.
- **Never mask failures:** Fix the underlying cause instead of disabling rules or skipping failing tests.

---

## 3. Verification Matrix (Customize per Project)

| Change Scope | Required Checks |
| :--- | :--- |
| `[e.g., Source code]` | `[e.g., lint + typecheck + tests + build]` |
| `[e.g., Config / Scripts]` | `[e.g., syntax check + dry-run]` |
| **Docs / Memory only** | `[Optional formatting/link check]` |

---

## 4. Irreversible / Destructive Command Guardrails
- Never run destructive data, environment, or production-targeting commands without explicit owner approval.
- Preview state-changing scripts (`--dry-run`, diff, or local test environment) before applying them to shared targets.
