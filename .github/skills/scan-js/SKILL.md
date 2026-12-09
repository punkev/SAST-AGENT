---
name: scan-js
description: Run a targeted Node.js, Express, NestJS, Fastify, Next.js, or TypeScript two-pass SAST scan and verify findings via @sast-verifier. Use when asked to security-audit a JavaScript or TypeScript backend/fullstack codebase.
argument-hint: '[node-or-ts-project-folder]'
user-invocable: true
disable-model-invocation: false
---

# Scan Node.js / TypeScript Project

Execute a targeted Node.js / JavaScript / TypeScript SAST scan on the attached source code using `@sast-js` (`.github/agents/sast-js.agent.md`) and `@sast-verifier` (`.github/agents/sast-verifier.agent.md`).

1. Read `.sast-agent/config/ignore-paths.yml` and ignore all media, test suites (`**/test/**`, `**/*.spec.*`), and build directories (`node_modules/**`, `dist/**`, `.next/**`).
2. **Step 0 (Automatic Pre-Scan Gate)**: Unless invoked with an active `RUN_DIR`, reuse an existing `JS SAST Run *` with `Status: pre-scan-complete` or **automatically execute `.\scripts\pre-scan.cmd -Targets "<attached_paths>" -ScanType JS`** first before scanning code (falling back to manual `JS SAST Run {N+1}` + `search` only if unavailable/declined).
3. **Pass 1 (Seed-and-Delta) & Step 1.5 (Config-First)**: Seed from `{RUN_DIR}/pre-scan-index.json` (`hotspots[]`, `entryPoints[]`, `sinks[]`) and inspect `unmatchedHandlerFiles[]`. Audit global configs (`package.json`, `.env*`, Helmet/CORS/CSRF, validation pipes) before Pass 2.
4. **Pass 2**: Perform targeted ±40-line bidirectional taint and Flow C auth/IDOR/mass-assignment analysis in batches of 3–5 items (tracking via `todo`), writing candidate findings to `{RUN_DIR}/candidates-js.md`.
5. Route `{RUN_DIR}/candidates-js.md` through `@sast-verifier` (sole writer of `{RUN_DIR}/findings.md`), auto-export JSON/SARIF via `scripts/export-findings.cmd`, and save all scan documents inside `{RUN_DIR}/`.

Do not modify application source code. All findings must reference real code evidence.
