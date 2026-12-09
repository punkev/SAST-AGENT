# SAST Multi-Agent Framework — Copilot Instructions

This repository defines a specialized Static Application Security Testing (SAST) multi-agent framework designed for GitHub Copilot in VS Code. It audits Java/Spring and JavaScript/Node.js/TypeScript applications for critical vulnerabilities across HTTP endpoints, message queues, schedulers, template engines (SSTI), file upload handlers, security middleware, ReDoS/resource starvation, race conditions, log injection, weak crypto/PRNG, hardcoded secrets, and exhaustive SQL/persistence layer injections.

---

## 1. Quick Start: How to Scan

1. Open VS Code with this repository or open GitHub Copilot Chat.
2. **Attach your target project source code folder(s)** to the chat.
3. Run one of the slash prompts or invoke an agent:

| Prompt | Agent Invoked | Purpose |
|---|---|---|
| `/scan` | `@sast-orchestrator` | **(Recommended)** Auto-detects language, enforces ignore rules, indexes surfaces, runs code taint & secrets scan |
| `/scan-sql` | `@sast-sql` | Full audit of controllers, services, repositories, and procedures for all SQLi types |
| `/scan-java` | `@sast-java` | Direct Two-Pass Java/Spring scan (REST, Kafka/RabbitMQ/SQS, SSTI, ReDoS, Race Conditions, Uploads, Taint) |
| `/scan-js` | `@sast-js` | Direct Two-Pass Node.js/TS scan (Express/NestJS/Next.js, BullMQ, SSTI, Prototype Pollution, ReDoS, Taint) |
| `/scan-secrets` | `@sast-secrets` | Dedicated hardcoded secrets scan across all folders (with separate production vs. test sections) |
| `/resume-scan` | `@sast-resume` | Continues an interrupted scan from the target run folder's `scan-progress.md` |
| `/rescan` | `@sast-resume` | Re-analyzes all indexed entry points in a brand-new sequential run folder |
| `/retest` | `@sast-retest` | Verifies whether reported vulnerabilities are fixed in updated source code, generates Burp PoC evidence |

---

## 2. Specialized Multi-Agent Roles

| Agent | File | Specialty |
|---|---|---|
| `@sast-orchestrator` | `.github/agents/sast-orchestrator.agent.md` | Pre-scan ignore enforcement, ecosystem detection, surface indexing, dispatching |
| `@sast-sql` | `.github/agents/sast-sql.agent.md` | Deep SQL, PL/SQL, Native Query, Blind & 2nd Order SQLi scanner with sequential run tracking (`SQL Check Run <N>`) |
| `@sast-java` | `.github/agents/sast-java.agent.md` | Two-pass Java taint engine (REST, queues, SpEL, JNDI, deserialization, SSRF, SQLi, ReDoS, Race Conditions, Uploads) |
| `@sast-js` | `.github/agents/sast-js.agent.md` | Two-pass Node/TS taint engine (routes, workers, prototype pollution, NoSQLi, eval, SSRF, ReDoS, Event Loop Starvation) |
| `@sast-secrets` | `.github/agents/sast-secrets.agent.md` | Deep hardcoded credential & token discovery with dual-section (Prod vs. Test) reporting |
| `@sast-verifier` | `.github/agents/sast-verifier.agent.md` | False-positive elimination, CVSS v3.1 scoring, Burp PoC generation, markdown report writing |
| `@sast-resume` | `.github/agents/sast-resume.agent.md` | Resume & rescan state coordinator |
| `@sast-retest` | `.github/agents/sast-retest.agent.md` | Fix verification, retest verdicts (Fixed/Partial/Not Fixed/Inconclusive), Burp PoC evidence generation |

---

## 3. Scan Output & Run Directories

All scan outputs are written into **isolated, sequential per-run directories** under `.sast-agent/output/` (gitignored), following `.github/instructions/output-run-management.instructions.md`. Every time any agent runs, all docs and artifacts for that run stay together in their own run folder (`{RunPrefix} {N+1} - {target_slug}/`):

- **Full & Language SAST Scans (`@sast-orchestrator`, `@sast-java`, `@sast-js`)**:
  - `.sast-agent/output/SAST Run {N+1} - {target_slug}/` (or `Java SAST Run ...` / `JS SAST Run ...` when run standalone)
  - Contains `pre-scan-index.json` (when pre-scanned via `scripts/pre-scan.cmd`), `candidates-{stack}.md` (raw scanner output), `findings.md` (solely written by `@sast-verifier`), `secrets-findings.md` (when secrets pass runs), `scan-progress.md`, plus `findings.json` & `findings.sarif` (generated via `scripts/export-findings.cmd`).
- **SQL Injection Scans (`@sast-sql`)**:
  - `.sast-agent/output/SQL Check Run {N+1} - {target_slug}/`
  - Contains `findings.md`, `scan-progress.md`, `summary.md`, and `findings.json`.
- **Secrets-Only Scans (`@sast-secrets`)**:
  - `.sast-agent/output/Secrets Run {N+1} - {target_slug}/`
  - Contains `secrets-findings.md` and `scan-progress.md`.
- **Retest Reports (`@sast-retest`)**:
  - `.sast-agent/output/Retest Run {N+1} - {target_slug}/`
  - Accepts either an issue `.md` file or a prior scan's `findings.json`; writes `retest-report.md` (with Run-to-Run Diff Summary, code traces, and Burp PoC requests) and `retest-results.json`.

---

## 4. Core Scanning Rules & Mandates

- **Strict Scope Exclusion**: `.sast-agent/config/ignore-paths.yml` is the single source of truth (referenced by `.github/instructions/ignore-patterns.instructions.md`). Never read media, fonts, documents, or build artifacts into context.
- **Config-First & Targeted Reads**: Scanners audit global security middleware/configs (`Step 1.5`) before Pass 2 taint tracing, search first, and read ±40-line slices to conserve context.
- **Candidate → Verifier Sole Ownership**: `@sast-java` / `@sast-js` emit raw candidates to `{RUN_DIR}/candidates-*.md`; only `@sast-verifier` writes `{RUN_DIR}/findings.md` (then `scripts/export-findings.cmd` deterministically parses Markdown into `findings.json` + `findings.sarif`).
- **Pre-Scan Fast-Path (Seed-and-Delta)**: If `{RUN_DIR}/pre-scan-index.json` exists (generated by `scripts/pre-scan.cmd`), scanners seed Pass 1 from `hotspots[]` + `defensesSummary`, inspect `unmatchedHandlerFiles[]` + custom wrappers as a quick Delta Check (so unindexed endpoints and Flow C IDOR/Auth flaws are never missed), and proceed to Step 1.5 / Pass 2.
- **Secrets in Test Files**: `@sast-secrets` scans all folders including tests, but isolates test findings into a dedicated section in `{RUN_DIR}/secrets-findings.md`.
- **No Code Modifications**: Agents NEVER modify application source code. All output is written to an isolated per-run directory under `.sast-agent/output/`.
- **Zero Hallucination / Real Code**: Every finding must reference real file paths, line numbers, and verbatim code blocks.
- **Burp PoCs for High/Crit**: Critical and High severity general code findings must provide copy-pasteable Burp Suite HTTP requests.
- **Mandatory Evidences for SQL Scans (`@sast-sql`)**:
  - Sample Burp Suite raw HTTP request is **MANDATORY for EACH and EVERY finding reported** (regardless of severity).
  - Mermaid dataflow flowchart (Front-End User ➔ Controller ➔ Service ➔ Repository ➔ DB) is **MANDATORY**.
  - Non-technical plain-English justification (why it occurred and business risk) is **MANDATORY**.
