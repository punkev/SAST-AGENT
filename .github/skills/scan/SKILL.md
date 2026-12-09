---
name: scan
description: Run a full end-to-end SAST security audit (stack detection, parallel taint + secrets scan, verification) into an isolated run folder. Use when the user asks to security-scan, audit, or run SAST on attached source code or workspace folders.
argument-hint: '[target-folder-or-pre-scan-dir]'
user-invocable: true
disable-model-invocation: false
---

# Run Full SAST Scan

Delegate and execute an end-to-end security audit on the attached source code folders using the `@sast-orchestrator` agent (`.github/agents/sast-orchestrator.agent.md`).

1. **Step 0**: Enforce `.sast-agent/config/ignore-paths.yml` and `.github/instructions/ignore-patterns.instructions.md` — ignore all media, documents, fonts, binaries, test files (except via `@sast-secrets`), and build caches.
2. **Step 2 (Automatic Pre-Scan Gate)**: Reuse an existing `RUN_DIR` with `Status: pre-scan-complete` if present; otherwise **automatically run `.\scripts\pre-scan.cmd -Targets "<attached_paths>" -ScanType SAST`** first before reading target source files (falling back to manual `SAST Run {N+1}` + `search` only if unavailable/declined). Read `{RUN_DIR}/pre-scan-index.json`.
4. **Step 3**: Dispatch code scanners (`@sast-java` / `@sast-js`, running Config-First Step 1.5 + Pass 2 taint into `{RUN_DIR}/candidates-*.md`) and `@sast-secrets` (`{RUN_DIR}/secrets-findings.md`) **in parallel** with `RUN_DIR`.
5. **Step 4**: Route `{RUN_DIR}/candidates-*.md` through `@sast-verifier` (sole writer of `{RUN_DIR}/findings.md`) to eliminate false positives, score CVSS v3.1, and build Burp PoCs.
5. **Step 5**: Finalize `{RUN_DIR}/scan-progress.md`, automatically run `.\scripts\export-findings.cmd -RunDir "{RUN_DIR}"` to produce `findings.json` + `findings.sarif`, and report all artifact links inside `{RUN_DIR}/`.

Do not modify application source code. Never invent unverified vulnerabilities.
