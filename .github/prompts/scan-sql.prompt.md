---
agent: sast-sql
description: Run an exhaustive SQL, PL/SQL, Native Query, Blind, and 2nd-Order SQL Injection audit across attached folders.
---

# Full SQL Injection Audit Across All Layers & Modules

Execute an end-to-end SQL injection audit on all attached codebase folder(s) using `@sast-sql`:

1. Initialize or inherit an isolated `.sast-agent/output/SQL Check Run {N+1} - {target_slug}/` folder (`RUN_DIR`) per `.github/instructions/output-run-management.instructions.md` (reusing `pre-scan-index.json` in Seed-and-Delta mode if present).
2. Execute **Phase 1 (Entry & Sink Discovery + Delta Check)**, **Phase 1.5 (Global DB/ORM Config)**, and **Phase 2 (Taint Propagation in batches of 3–5)** using `.github/instructions/sql-injection-checklist.instructions.md`.
3. Write all verified findings in `{RUN_DIR}/findings.md` adhering to `.github/instructions/sql-finding-format.instructions.md` (`FINDING-SQL-{NNN}` with clickable links, Mermaid flowchart, non-technical justification, vulnerable & fixed code, and mandatory Burp Suite request on every finding), finalize `{RUN_DIR}/summary.md` + `{RUN_DIR}/scan-progress.md`, and run `scripts/export-findings.cmd` for `findings.json` / SARIF.

Do not modify application source code. Never report unverified findings.
