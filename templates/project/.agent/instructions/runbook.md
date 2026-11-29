# Runbook & Verification Matrix

> Standard commands and required verification checks for **[PROJECT_NAME]**.

## Standard Commands
```bash
# Install dependencies
# [e.g., pnpm install]

# Typecheck
# [e.g., pnpm typecheck]

# Lint
# [e.g., pnpm lint]

# Unit / Integration Tests
# [e.g., pnpm test]

# Build
# [e.g., pnpm build]
```

## Verification Matrix (Run What Matches Your Diff)

| Change Scope | Required Checks |
| :--- | :--- |
| **Backend / API** | `[e.g., typecheck + lint + unit/e2e tests for touched module + build]` |
| **Frontend / UI** | `[e.g., typecheck + lint + component tests + build]` |
| **Database / Schema** | `[e.g., schema validate + generate + migration dry-run]` |
| **Docs / Config only** | `[e.g., syntax/lint check if applicable]` |

## Migration Safety Checklist
- Never run destructive migrations against shared or production databases without explicit approval.
- Verify rollback / backward compatibility for additive vs breaking schema changes.
