---
name: scan-secrets
description: Run a dedicated hardcoded secrets, symmetric encryption keys, cloud tokens, and credentials audit across production and test files. Use when asked to find hardcoded secrets, keys, passwords, or tokens.
argument-hint: '[target-folder-or-folders]'
user-invocable: true
disable-model-invocation: false
---

# Scan Hardcoded Secrets & Credentials

Run `@sast-secrets` (`.github/agents/sast-secrets.agent.md`) to perform a dedicated credentials and cryptographic key discovery audit on the attached codebase.

1. **Scope**: Scan all production source files, configuration files (`application*.yml`, `package.json`, `pom.xml`, `.env*`, scripts), AND all test files / directories (`src/test/**`, `**/tests/**`, `**/__tests__/**`, `**/mocks/**`, `**/fixtures/**`).
2. **Exclusions**: Ignore media files, documents, fonts, compiled binaries, and vendor caches per `.sast-agent/config/ignore-paths.yml`.
3. **Automatic Pre-Scan Gate & Detection**: Unless invoked with an active `RUN_DIR`, reuse an existing `Secrets Run *` with `Status: pre-scan-complete` or **automatically execute `.\scripts\pre-scan.cmd -Targets "<attached_paths>" -ScanType Secrets`** first before reading files. Seed from `pre-scan-index.json` (`secretHitLocations[]`) plus a quick delta `search` (falling back to all 5 passes in `.github/instructions/secret-detection.instructions.md` if pre-scan is unavailable).
4. **Dual-Section Reporting & Export**: Write `{RUN_DIR}/secrets-findings.md` separated into **Section 1: Production & Configuration Secrets** and **Section 2: Test Files & Fixtures Secrets**, and when standalone run `.\scripts\export-findings.cmd -RunDir "{RUN_DIR}"` for masked `findings.json` + SARIF.
5. **Masking**: Always mask sensitive tokens (e.g., `AKIA...7FQ2`, `sk_live_51...abc`).

Do not modify application source code.
