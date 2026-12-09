---
applyTo: "**"
description: Standard for isolating every agent run's documents and artifacts into sequential per-run directories under .sast-agent/output/.
---

# Output Run Folder Management Standard

**MANDATE FOR ALL AGENTS**:
Every time any agent is run on one or more source code folders, **ALL** scan documents, progress checklists, indexes, and report artifacts **MUST** be saved inside a dedicated, isolated run directory under `.sast-agent/output/`.
**NEVER** write loose scan artifacts (`findings.md`, `secrets-findings.md`, `scan-progress.md`, `retest-*.md`, etc.) directly into `.sast-agent/output/` root or overwrite an existing run's folder (except when `@sast-resume` is explicitly resuming an incomplete run).

---

## 1. Run Directory Naming Convention

All run folders live directly under `.sast-agent/output/` using sequential numbering plus a target slug:

```
.sast-agent/output/{RunPrefix} {N+1} - {target_slug}/
```

### Target Slug (`{target_slug}`)
- **Single attached folder** (e.g., `orders-service`): use the folder basename (`orders-service`).
- **Multiple attached folders** (e.g., `orders-service` and `auth-service`): join up to 2 basenames with `+` (`orders-service+auth-service`). If 3 or more folders are attached, use `{first}+{second}+{k}-more` (e.g., `orders-service+auth-service+2-more`).
- Sanitize any characters unsafe for paths (replace spaces or special chars with `-`).

### Sequential Counter (`{N+1}`)
1. Inspect `.sast-agent/output/` for existing directories starting with `{RunPrefix} <integer>`.
2. Extract the highest existing integer `N` (ignore the ` - {target_slug}` suffix when parsing `N`). If none exist, `N = 0`.
3. Create the new folder: `.sast-agent/output/{RunPrefix} {N+1} - {target_slug}/`.

### Prefix Mapping by Agent

| Entry Agent (Standalone Invocation) | `{RunPrefix}` | Example Folder |
|---|---|---|
| `@sast-orchestrator` (`/scan`) | `SAST Run` | `.sast-agent/output/SAST Run 1 - orders-api/` |
| `@sast-java` (`/scan-java`) | `Java SAST Run` | `.sast-agent/output/Java SAST Run 1 - orders-api/` |
| `@sast-js` (`/scan-js`) | `JS SAST Run` | `.sast-agent/output/JS SAST Run 1 - web-bff+auth/` |
| `@sast-sql` (`/scan-sql`) | `SQL Check Run` | `.sast-agent/output/SQL Check Run 1 - orders-api/` |
| `@sast-secrets` (`/scan-secrets`) | `Secrets Run` | `.sast-agent/output/Secrets Run 1 - orders-api/` |
| `@sast-retest` (`/retest`) | `Retest Run` | `.sast-agent/output/Retest Run 1 - orders-api/` |
| `@sast-verifier` (standalone) | `Verification Run` | `.sast-agent/output/Verification Run 1 - orders-api/` |

---

## 2. Orchestrator vs. Sub-Agent Handoff Rule (`RUN_DIR`)

- **Parent / Entry Agent**: The agent invoked by the user creates the single `RUN_DIR` at the start of the run and passes the exact `RUN_DIR` path to every sub-agent it invokes.
- **Delegated Sub-Agent**:
  - If invoked **by a parent agent** with an active `RUN_DIR`: write **all** artifacts (`scan-progress.md`, `findings.md`, `secrets-findings.md`, `summary.md`, etc.) strictly inside that passed `RUN_DIR`. Do **not** create a second run directory.
  - If invoked **directly/standalone** by the user (no `RUN_DIR` provided): initialize a new sequential `RUN_DIR` under `.sast-agent/output/` using the table above.

---

## 3. Artifacts Stored Inside Each `RUN_DIR`

Every run folder is self-contained with all docs and artifacts from that scan:

- **Full / Language SAST Scans** (`SAST Run`, `Java SAST Run`, `JS SAST Run`):
  - `pre-scan-index.json` — Deterministic Pass 1 index (when `scripts/pre-scan.ps1` is used)
  - `scan-progress.md` — Attack surface inventory, target paths, and live progress checklist
  - `candidates-java.md` / `candidates-js.md` — Raw scanner candidates routed to `@sast-verifier`
  - `findings.md` — Final verified vulnerabilities report (solely written by `@sast-verifier`)
  - `findings.json` — Machine-readable structured findings (convertible to `findings.sarif` via `scripts/json-to-sarif.ps1`)
  - `secrets-findings.md` — Dual-section hardcoded secrets report (when `@sast-secrets` runs)
  - `summary.md` — Executive summary (optional/when applicable)
- **SQL Injection Scans** (`SQL Check Run`):
  - `pre-scan-index.json` (optional), `scan-progress.md`, `findings.md`, `summary.md`, `findings.json`
- **Secrets-Only Scans** (`Secrets Run`):
  - `pre-scan-index.json` (optional), `secrets-findings.md`, `scan-progress.md`, `findings.json` (masked only)
- **Retest Runs** (`Retest Run`):
  - `retest-report.md` — Full retest verdicts, traces, Run-to-Run Diff Summary, and Burp PoCs
  - `retest-results.json` — Machine-readable retest verdicts and diff metadata

---

## 4. Resume & Rescan Behavior (`@sast-resume`)

- **Resume Mode (`/resume-scan`)**:
  - Inspect `.sast-agent/output/` to find the target run folder with incomplete `- [ ]` items in `scan-progress.md` (use the user-specified run folder, or default to the most recent incomplete run folder).
  - Pass that existing `RUN_DIR` to sub-agents so resumed outputs stay in the same folder.
- **Rescan Mode (`/rescan`)**:
  - Locate the previous run folder to reuse its discovered attack surface inventory, **then create a brand-new sequential run folder** (`SAST Run {N+1} - {target_slug}/`) with reset `- [ ]` checkboxes so previous run artifacts remain completely intact.

---

## 5. Automatic Pre-Scan Gate & Post-Scan Export Protocol

### A. Mandatory Step 0 Pre-Scan Gate (Before Scanning Source Code)
- **Delegated Sub-Agent (Active `RUN_DIR` Provided)**: Do **NOT** re-run `pre-scan.cmd` (avoids spawning duplicate run folders during parallel fan-out). Reuse the passed `RUN_DIR` and read `{RUN_DIR}/pre-scan-index.json` if present.
- **Standalone / Entry Agent (No `RUN_DIR` Provided)**:
  1. First check `.sast-agent/output/` for a recent folder matching the attached target(s) whose `scan-progress.md` shows `Status: pre-scan-complete`. If present, reuse that `RUN_DIR`.
  2. Otherwise, check for `scripts/pre-scan.cmd` (`.\scripts\pre-scan.cmd` or resolved `SAST-AGENT\scripts\pre-scan.cmd` when running from another workspace root) and **execute it first** via `execute` before reading target code:
     - `@sast-orchestrator` → `-ScanType SAST` | `@sast-java` → `-ScanType Java` | `@sast-js` → `-ScanType JS` | `@sast-sql` → `-ScanType SQL` | `@sast-secrets` → `-ScanType Secrets`
     - Command: `.\scripts\pre-scan.cmd -Targets "<comma-separated local attached paths>" -ScanType <Type>`
  3. Capture the printed `RUN_DIR:` path, read `{RUN_DIR}/pre-scan-index.json`, and **only then** proceed to Pass 1 Delta Check (`unmatchedHandlerFiles[]`) → Step 1.5 Config → Pass 2 Taint.
  4. **Graceful Fallback**: If `scripts/pre-scan.cmd` cannot be located, attached paths are non-local, or command execution fails/is declined, initialize `RUN_DIR` manually per Section 1 and execute Pass 1 using `search` + `read`.

### B. Automatic Post-Scan JSON & SARIF Export
After finalizing `{RUN_DIR}/findings.md`, `{RUN_DIR}/secrets-findings.md` (standalone), or `{RUN_DIR}/retest-report.md`, execute `.\scripts\export-findings.cmd -RunDir "{RUN_DIR}"` (if available and permitted) to generate `findings.json`, `findings.sarif`, and/or `retest-results.json`.
