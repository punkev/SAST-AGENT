# Enterprise SAST Multi-Agent Framework for VS Code Copilot

A specialized, multi-agent Static Application Security Testing (SAST) framework engineered for GitHub Copilot in Visual Studio Code. It performs deep, two-pass taint and data-flow analysis across Java/Spring and JavaScript/Node.js/TypeScript codebases, alongside a dedicated credentials and secret discovery engine and a deep-diving SQL injection security scanner.

---

## Key Capabilities

- **Automatic Ecosystem Detection**: Identifies Java/JVM vs. Node.js/TypeScript vs. Polyglot workspaces, build tools (Maven, Gradle, npm, pnpm, yarn), and frameworks (Spring Boot, Quarkus, NestJS, Express, Next.js).
- **Master Pre-Scan Ignore Matrix**: Automatically excludes all media, documents, fonts, binaries, and build caches before reading files into LLM context.
- **Dedicated Hardcoded Secrets Engine (`@sast-secrets`)**: Comprehensive detection of API keys, tokens, base64-encoded credentials, private keys, database passwords, and cloud keys across all folders, with clean separation between **Production Secrets** and **Test/Mock Secrets**.
- **Deep-Diving SQL Injection Scanner (`@sast-sql`)**: Audits single or multiple attached folders for all SQLi variants (Classic in-band, Native Queries, Boolean/Time Blind, 2nd-Order Stored, PL/SQL, ORM, and Dynamic Structural Clauses), organizing findings into sequential `SQL Check Run <N>` folders with mandatory Burp Suite requests and non-technical Mermaid flowcharts.
- **Expanded Attack Surface Coverage**: Audits REST/HTTP controllers, WebFlux reactive routes, **Message Queues** (Kafka, RabbitMQ, SQS, BullMQ), **Background Schedulers**, **Template Engines (SSTI)** (Thymeleaf, JSP, EJS, Pug, Handlebars), **File Upload Handlers**, and **Security Middleware**.
- **Comprehensive Vulnerability Taxonomy Beyond OWASP Top 10**:
  - **OWASP Web & API Top 10**: SQLi, NoSQLi, Command Injection, SSTI, Deserialization (Jackson, SnakeYAML, native), Broken Object-Level Auth (BOLA/IDOR), SSRF, Path Traversal / Zip Slip, XSS.
  - **CWE Top 25 & SANS Top 25 Extensions**:
    - **Resource Exhaustion & ReDoS (CWE-1333, CWE-400, CWE-834)**: Catastrophic regex backtracking, unbounded stream buffering, Node.js event-loop starvation.
    - **Concurrency & Race Conditions (CWE-362, CWE-367, CWE-366)**: Spring singleton bean mutable state pollution, Check-Then-Act TOCTOU double-spend flaws without database locks.
    - **Insecure File Upload & Temp Files (CWE-434, CWE-436, CWE-377)**: MIME spoofing, SVG script execution, world-readable temp files.
    - **Log Injection & Information Exposure (CWE-117, CWE-532, CWE-209)**: CRLF log forging in SLF4J/Winston, sensitive data in logs, verbose stack traces in HTTP responses.
    - **SSL/TLS Validation & Insecure Transport (CWE-295, CWE-319, CWE-1385)**: All-trusting `TrustManager`, `rejectUnauthorized: false`, Cross-Site WebSocket Hijacking (CSWSH).
    - **Weak Randomness & Session Lifecycle (CWE-330, CWE-384, CWE-613, CWE-1004)**: `java.util.Random`/`Math.random()` in security tokens/OTPs, session fixation, missing cookie flags (`HttpOnly`, `Secure`, `SameSite`).
    - **Open URL Redirection & HTTP Response Splitting (CWE-601, CWE-113, CWE-644)**: Unvalidated redirects, header injection, cache deception.
- **Two-Pass Taint Engine**: 
  - **Pass 1**: Surface & Sink Discovery (indexes entry points and locates dangerous sink signatures).
  - **Pass 2**: Deep Bidirectional Taint Analysis (traces sources forward to sinks and dangerous sinks backward to entry points).
- **False-Positive Elimination & Triage**: Dedicated `@sast-verifier` agent cross-examines candidate findings against framework mitigations, parameter binding, concurrency locks, and DTO validators.
- **Actionable Reporting & Exploitation PoCs**: Markdown report with CVSS v3.1 vectors, CWE classification, bidirectional source-to-sink traces, production-ready fix diffs, copy-pasteable Burp Suite PoCs, and Mermaid dataflow flowcharts.

---

## Architecture Overview

```
                               ┌──────────────────────────────────────────────┐
                               │            GitHub Copilot Chat               │
                               │  (User attaches source code folder & prompt) │
                               └──────────────────────┬───────────────────────┘
                                                      │
                                                      ▼
                               ┌──────────────────────────────────────────────┐
                               │             @sast-orchestrator               │
                               │  - Step 0: Enforce Master Ignore Matrix      │
                               │  - Step 1: Detect Language & Framework Stack │
                               │  - Step 2: Initialize Attack Surface & State │
                               │  - Step 3: Dispatch to Specialized Agents    │
                               └──────┬───────────────┬───────────────┬───────┘
                                      │               │               │
                     Java / JVM Stack │               │ Secrets Scan  │ Node / JS / TS Stack
                                      ▼               ▼               ▼
            ┌─────────────────────────────┐ ┌─────────────────────┐ ┌─────────────────────────────┐
            │         @sast-java          │ │    @sast-secrets    │ │          @sast-js           │
            │  Pass 1: Sinks & Sources    │ │  Audits all folders │ │  Pass 1: Sinks & Sources    │
            │    - REST / JAX-RS / WebFlux│ │  including tests:   │ │    - Express / NestJS / Next│
            │    - Kafka / RabbitMQ / SQS │ │  - Section 1: Prod  │ │    - BullMQ / KafkaJS       │
            │    - Thymeleaf / JSP SSTI   │ │  - Section 2: Test  │ │    - EJS / Pug SSTI         │
            │  Pass 2: Bidirectional Taint│ │  Outputs to         │ │  Pass 2: Bidirectional Taint│
            │    - Source -> Service -> DB│ │  secrets-findings.md│ │    - Route -> Service -> DB │
            └──────────────┬──────────────┘ └─────────────────────┘ └──────────────┬──────────────┘
                           │                                                       │
                           ├───────────────────────────────────────────────────────┤
                           │                                                       │
                           │  Specialized SQL Deep Audit: @sast-sql                │
                           │  - Classic, Blind, Native Query, PL/SQL, 2nd-Order    │
                           │  - Outputs to: output/SQL Check Run <N>/              │
                           │                                                       │
                           └───────────────────────────┬───────────────────────────┘
                                                       │ Candidate Findings
                                                       ▼
                               ┌──────────────────────────────────────────────┐
                               │               @sast-verifier                 │
                               │  - Validate Data Flow & Eliminate FPs        │
                               │  - Verify Framework Sanitizers & Validations │
                               │  - Assign CWE, OWASP & CVSS v3.1 Vector      │
                               │  - Generate Burp Suite PoC                   │
                               │  - Write / Append to output/findings.md      │
                               └──────────────────────────────────────────────┘
```

---

## How to Use

1. Open this repository in VS Code (or have its instructions loaded).
2. Open **GitHub Copilot Chat**.
3. **Attach your target project folder(s)** (single or multiple attached folders).
4. Run a slash skill (`/`), describe your audit goal in Copilot Agent Mode (auto-discovered via `.github/skills/`), or invoke a specialized `@sast-*` agent directly:

### Available Skills (`/commands`)

| Command | Skill File | Description |
|---|---|---|
| `/scan` | `.github/skills/scan/SKILL.md` | **(Recommended)** Runs full automated scan with language auto-detection, parallel taint + secrets scan, and verification |
| `/scan-sql` | `.github/skills/scan-sql/SKILL.md` | Deep SQLi audit across attached folders (Classic, Blind, Native Query, PL/SQL, 2nd-Order). Saves to `SQL Check Run <N>` |
| `/scan-secrets` | `.github/skills/scan-secrets/SKILL.md` | Dedicated hardcoded secrets and credentials scan across all folders (with separate production vs. test sections) |
| `/scan-java` | `.github/skills/scan-java/SKILL.md` | Targeted Java / Spring / Struts / Servlet scan |
| `/scan-js` | `.github/skills/scan-js/SKILL.md` | Targeted Node.js / Express / NestJS / Next.js / TypeScript scan |
| `/resume-scan` | `.github/skills/resume-scan/SKILL.md` | Resumes an interrupted scan from the target run folder's `scan-progress.md` |
| `/rescan` | `.github/skills/rescan/SKILL.md` | Re-evaluates indexed surfaces in a brand-new sequential run folder |
| `/retest` | `.github/skills/retest/SKILL.md` | Verifies whether reported vulnerabilities are fixed, partially fixed, or still exist, and generates Burp PoCs |

> **Tip for scanning external workspaces**: Add `"C:\\path\\to\\SAST-AGENT\\.github\\skills": true` under `chat.agentSkillsLocations` in your VS Code User `settings.json` (or copy `.github/skills/*` into `~/.copilot/skills/`) so Copilot discovers all skills in any workspace.

---

## Repository Structure

```
SAST-AGENT/
├── .github/
│   ├── copilot-instructions.md              # Master Copilot chat config & orchestration rules
│   ├── agents/
│   │   ├── sast-orchestrator.agent.md       # Ecosystem detector & orchestrator agent
│   │   ├── sast-sql.agent.md                # Dedicated deep SQLi scanner agent (SQL Check Run <N>)
│   │   ├── sast-java.agent.md               # Two-pass Java/Spring scanner agent
│   │   ├── sast-js.agent.md                 # Two-pass Node.js/TypeScript scanner agent
│   │   ├── sast-secrets.agent.md            # Hardcoded secrets scanner (Prod vs. Test)
│   │   ├── sast-verifier.agent.md           # Verification, FP elimination & sole writer of findings.md
│   │   ├── sast-resume.agent.md             # Resume / rescan coordinator agent
│   │   └── sast-retest.agent.md             # Post-fix retest & Burp PoC verification agent
│   ├── instructions/
│   │   ├── ignore-patterns.instructions.md        # Master exclusion mandate (points to ignore-paths.yml)
│   │   ├── output-run-management.instructions.md  # Isolated per-run RUN_DIR folder standard
│   │   ├── java-owasp-checklist.instructions.md   # Java/Spring OWASP & CWE Top 25 sink checklist
│   │   ├── js-owasp-checklist.instructions.md     # Node.js/TS OWASP & CWE Top 25 sink checklist
│   │   ├── secret-detection.instructions.md       # Secret regexes, signatures & heuristics
│   │   ├── finding-format.instructions.md         # Standard & composite report schema, CVSS v3.1 & Burp PoC rules
│   │   ├── sql-finding-format.instructions.md     # Dedicated FINDING-SQL-NNN template (Mermaid + Burp PoC)
│   │   ├── sql-injection-checklist.instructions.md # Exhaustive SQL, PL/SQL & ORM checklist
│   │   ├── retest-methodology.instructions.md     # Retest verification checklists & verdict matrix
│   │   ├── retest-finding-format.instructions.md  # Retest report markdown format specification
│   │   └── skill-authoring.instructions.md        # Mandate: all new prompts live under .github/skills/
│   └── skills/
│       ├── scan/SKILL.md                          # /scan — Full automated SAST skill
│       ├── scan-sql/SKILL.md                      # /scan-sql — Deep SQL injection audit skill
│       ├── scan-secrets/SKILL.md                  # /scan-secrets — Hardcoded secrets scan skill
│       ├── scan-java/SKILL.md                     # /scan-java — Targeted Java/Spring/Struts skill
│       ├── scan-js/SKILL.md                       # /scan-js — Targeted Node.js/TypeScript skill
│       ├── resume-scan/SKILL.md                   # /resume-scan — Resume interrupted scan skill
│       ├── rescan/SKILL.md                        # /rescan — Fresh sequential rescan skill
│       └── retest/SKILL.md                        # /retest — Vulnerability fix retest skill
├── scripts/
│   ├── pre-scan.ps1                         # Deterministic zero-LLM Pass 1 indexer (creates RUN_DIR)
│   ├── pre-scan.cmd                         # Windows CMD wrapper (bypasses ExecutionPolicy)
│   ├── export-findings.ps1                  # Parses findings/secrets/retest .md -> JSON + SARIF
│   ├── export-findings.cmd                  # Windows CMD wrapper (bypasses ExecutionPolicy)
│   ├── json-to-sarif.ps1                    # Exports findings.json to SARIF 2.1.0 (findings.sarif)
│   └── json-to-sarif.cmd                    # Windows CMD wrapper (bypasses ExecutionPolicy)
├── .vscode/
│   ├── settings.json                        # Copilot instruction registrations
│   └── tasks.json                           # One-click Pre-Scan & Export JSON/SARIF VS Code tasks
├── .sast-agent/
│   ├── config/
│   │   └── ignore-paths.yml                 # Master pre-scan ignore matrix
│   ├── templates/
│   │   ├── retest-issue-template.md         # Standardized input template for @sast-retest
│   │   └── pdf-to-retest-prompts.md         # AI prompts to convert PDF pentest reports to .md
│   └── output/                              # (Generated during scans - gitignored; one folder per run)
│       ├── SAST Run 1 - orders-api/         # Full orchestrated scan run folder
│       │   ├── pre-scan-index.json          # Optional deterministic Pass 1 index
│       │   ├── findings.md                  # Verified vulnerability report
│       │   ├── findings.json                # Machine-readable findings (SARIF-convertible)
│       │   ├── secrets-findings.md          # Dual-section secrets report
│       │   └── scan-progress.md             # Live surface inventory & checklist
│       ├── SQL Check Run 1 - orders-api/    # Sequentially created for SQL injection scans
│       │   ├── findings.md                  # Detailed findings report with flowcharts & fixes
│       │   ├── scan-progress.md             # Scanned components checklist
│       │   ├── summary.md                   # Executive summary for stakeholders
│       │   └── findings.json                # Machine-readable findings
│       ├── Secrets Run 1 - orders-api/      # Standalone secrets scan run folder
│       └── Retest Run 1 - orders-api/       # Vulnerability retest run folder
│           ├── retest-report.md             # Retest verdicts, Run-to-Run Diff & Burp PoCs
│           └── retest-results.json          # Machine-readable retest verdicts
├── .gitignore
├── AGENTS.md                                # Persistent workspace rules & skill-authoring memory
└── README.md
```

---

## Output Reports

Every time any agent runs on one or more attached source folders, **all scan documents and artifacts are saved inside a separate, isolated run directory** under `.sast-agent/output/` (per `.github/instructions/output-run-management.instructions.md`):

1. **General & Language Scans (`@sast-orchestrator`, `@sast-java`, `@sast-js`)**:
   - Directory: `.sast-agent/output/SAST Run {N+1} - {target_slug}/` (or `Java SAST Run ...` / `JS SAST Run ...` when run standalone).
   - Contains: `pre-scan-index.json` (when pre-scanned), `findings.md`, `findings.json`, `secrets-findings.md`, and `scan-progress.md`.
   - *(JSON + SARIF 2.1.0 Export)*: Run `.\scripts\export-findings.cmd -RunDir "{RUN_DIR}"` (or VS Code task `SAST: Export JSON & SARIF for Latest Run`) to deterministically generate `findings.json` and `findings.sarif` directly from Markdown without burning LLM output tokens.

2. **SQL Scans (`@sast-sql`)**:
   - Directory: `.sast-agent/output/SQL Check Run {N+1} - {target_slug}/`.
   - Contains:
     - `findings.md`: Complete report with file/line hyperlinks, vulnerable snippets, secure fixes, mandatory Burp Suite requests, and Mermaid dataflow flowcharts.
     - `scan-progress.md`: Scanned controllers, routes, and data access components.
     - `summary.md`: Executive metrics and taxonomy breakdown for non-technical stakeholders.
     - `findings.json`: Machine-readable structured export.

3. **Secrets-Only Scans (`@sast-secrets`)**:
   - Directory: `.sast-agent/output/Secrets Run {N+1} - {target_slug}/`.
   - Contains: `secrets-findings.md`, `findings.json` (masked), and `scan-progress.md`.

4. **Retest Runs (`@sast-retest`)**:
   - Directory: `.sast-agent/output/Retest Run {N+1} - {target_slug}/`.
   - Accepts either an issue `.md` file or a prior run's `findings.json`.
   - Contains: `retest-report.md` (with verdicts, Run-to-Run Diff Summary, code traces, and Burp PoCs) and `retest-results.json`.

### Automatic Pre-Scan & Export Execution (Plus Manual VS Code Tasks)
Every entry agent (`@sast-orchestrator`, `@sast-java`, `@sast-js`, `@sast-sql`, `@sast-secrets`) now has `'execute'` enabled and **automatically runs `scripts\pre-scan.cmd`** on your attached local path(s) before scanning code (unless an active `RUN_DIR` / `pre-scan-complete` folder is already present), and runs `scripts\export-findings.cmd` afterward to emit `findings.json` + `findings.sarif`.

You can also trigger either script manually or via VS Code **Tasks: Run Task** (`.vscode/tasks.json`):
```powershell
.\scripts\pre-scan.cmd -Targets "C:\path\to\service-a,C:\path\to\service-b" -ScanType SAST
.\scripts\export-findings.cmd
```
`pre-scan.cmd` supports folders, individual files, and paths with spaces — initializing `RUN_DIR` with `pre-scan-index.json` (ecosystem, frameworks, hotspots, defense signals, multi-line endpoints/sinks, `unmatchedHandlerFiles[]` for delta review, and Shannon-entropy secret hits) plus a pre-populated `scan-progress.md`.

---

## What Gets Checked

### SQL Injection Specialization (`sast-sql`)
- **Classic In-Band SQLi**: String concatenation, formatting, template literals in `SELECT`, `INSERT`, `UPDATE`, `DELETE`, and `UNION` queries.
- **Native Query Injections**: Java JPA `createNativeQuery()`, `@Query(..., nativeQuery = true)`, raw JDBC `Statement`, Sequelize `query()`, TypeORM raw queries, Prisma `$queryRawUnsafe()`.
- **Blind & Inferential SQLi**: Boolean-based conditional data inference and Time-based execution delays (`pg_sleep()`, `WAITFOR DELAY`, `SLEEP()`).
- **Second-Order / Stored SQLi**: Tainted data stored in databases or message queues retrieved and executed in downstream queries or background jobs.
- **PL/SQL & Stored Procedure Injections**: Oracle `EXECUTE IMMEDIATE`, dynamic PL/pgSQL `EXECUTE`, SQL Server `sp_executesql`, and procedure parameter concatenation.
- **ORM & Mapper Misconfigurations**: MyBatis `${param}` vs `#{param}`, Hibernate HQL/JPQL concatenation, dynamic QueryDSL pitfalls.
- **Dynamic Structural Injections**: Non-parameterizable clauses including `ORDER BY`, `GROUP BY`, dynamic table names, column names, and pagination (`LIMIT`/`OFFSET`).

### General OWASP Web & API Checks (`sast-java`, `sast-js`)
- **Broken Access Control**: Missing auth, IDOR/BOLA, privilege escalation, CORS
- **XSS**: Reflected, stored, DOM-based
- **SSRF**: User-controlled URLs in server-side HTTP clients
- **Broken Authentication**: Weak JWT, session issues, brute-force
- **Security Misconfiguration**: Debug mode, exposed endpoints, missing headers, XXE
- **Mass Assignment**: Direct model binding without field allowlists
- **Sensitive Data Exposure**: Passwords in responses, tokens in URLs, secrets in code
- **Deserialization**: Unsafe `ObjectInputStream`, Jackson default typing

---

## Finding Format

Every finding provides complete, traceable evidence:

| Field | General Scans | SQL Scans (`sast-sql`) |
|---|---|---|
| Title + Severity + CWE/OWASP | Required | Required |
| File + line number hyperlink | Required | **Required (Clickable Link)** |
| Endpoint / Controller mapping | Required | Required |
| Request flow trace | Required | Required |
| **Dataflow Flowchart (Mermaid)** | Optional | **MANDATORY (Front-End User → DB)** |
| **Non-Technical Justification** | Optional | **MANDATORY (Plain-English why & risk)** |
| Vulnerable code block | Required | **Required (Real source code)** |
| Secure fix code block | Required | **Required (Parameterized / safe code)** |
| Remediation steps | Required | Required |
| **Burp Suite Sample Request** | Critical + High only | **MANDATORY FOR EVERY ISSUE REPORTED** |

---

## License

MIT
