# Security & High-Risk Boundaries

> Baseline security rules for **[PROJECT_NAME]**.
> Read this file before touching secrets, access controls, untrusted inputs, or destructive operations. Add project-specific sensitive zones below.

---

## 1. Secrets & Sensitive Data
- **Never expose secrets:** Do not read, print, commit, or log `.env*` files, private keys, tokens, or credentials in code, tests, logs, or `.agent/memory/*`.
- **No hardcoded credentials:** Always load secrets from environment configuration or secret stores; use synthetic data in tests/fixtures.

---

## 2. Input, Access & Safety Baseline
- **Untrusted input:** Validate and sanitize external inputs (arguments, files, payloads, URLs, paths) at entry boundaries; avoid unsafe string interpolation into commands or queries.
- **Least privilege & fail closed:** Access checks should deny by default when identity or permission is missing/invalid; never bypass verification checks.
- **Safe logging & errors:** Avoid leaking sensitive data, internal secrets, or raw system internals in user-facing errors or logs.
- **Dependency hygiene:** Check necessity and trustworthiness before adding new dependencies; never disable certificate/signature verification in committed code.

---

## 3. High-Risk Approval Zones (STOP & Ask Before Changing)
Require explicit owner confirmation before modifying:
- Access control, authentication, or permission rules
- Data deletion, irreversible migrations, or shared-state mutations
- Security configurations, secret handling, or deployment/CI permissions
- **Project-specific sensitive areas:** `[Fill in critical modules, files, or flows for this project]`
