---
name: scan-sql
description: Run an exhaustive SQL, PL/SQL, Native Query, ORM, Blind, and 2nd-Order SQL Injection audit across attached codebase folders. Use when asked to check or audit SQL injection or persistence-layer vulnerabilities.
argument-hint: '[target-folder-or-folders]'
user-invocable: true
disable-model-invocation: false
---

# Full SQL Injection Audit Across All Layers & Modules

Execute an end-to-end SQL injection audit on all attached codebase folder(s) using `@sast-sql` (`.github/agents/sast-sql.agent.md`):

1. **Step 0 (Automatic Pre-Scan Gate)**: Unless invoked with an active `RUN_DIR`, reuse an existing `SQL Check Run *` with `Status: pre-scan-complete` or **automatically execute `.\scripts\pre-scan.cmd -Targets "<attached_paths>" -ScanType SQL`** first (falling back to manual `SQL Check Run {N+1}` initialization only if unavailable/declined).
2. Execute **Phase 1 (Seed-and-Delta Entry & Sink Discovery)**, **Phase 1.5 (Global DB/ORM Config)**, and **Phase 2 (Taint Propagation in batches of 3–5)** using `.github/instructions/sql-injection-checklist.instructions.md`.
3. Write all verified findings in `{RUN_DIR}/findings.md` adhering to `.github/instructions/sql-finding-format.instructions.md` (`FINDING-SQL-{NNN}` with clickable links, Mermaid flowchart, non-technical justification, vulnerable & fixed code, and mandatory Burp Suite request on every finding), finalize `{RUN_DIR}/summary.md` + `{RUN_DIR}/scan-progress.md`, and run `.\scripts\export-findings.cmd -RunDir "{RUN_DIR}"` for `findings.json` / SARIF.

Do not modify application source code. Never report unverified findings.
