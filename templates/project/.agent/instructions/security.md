# Security & High-Risk Boundaries

> Define project-specific security invariants and high-risk areas for **[PROJECT_NAME]**.

## Secrets & Credentials
- Never read, print, commit, or log `.env` files, private keys, API keys, or tokens.
- Keep environment-specific credentials out of git history and agent memory files.

## High-Risk Zones (Require Explicit Approval Before Modifying)
- **Authentication & Authorization:** `[e.g., guards, JWT/OIDC verification, RBAC/permissions]`
- **Tenant / Data Isolation:** `[e.g., every tenant-owned query must scope by tenantId / userId]`
- **Destructive Actions:** `[e.g., bulk deletes, schema drops, billing/payment flows]`
