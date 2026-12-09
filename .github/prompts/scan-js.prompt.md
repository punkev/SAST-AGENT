---
agent: sast-js
description: Run a targeted Node.js / TypeScript two-pass SAST scan and verify findings via @sast-verifier.
---

# Scan Node.js / TypeScript Project

Execute a targeted Node.js / JavaScript / TypeScript SAST scan on the attached source code using `@sast-js` and `@sast-verifier`.

1. Read `.sast-agent/config/ignore-paths.yml` and ignore all media, test suites (`**/test/**`, `**/*.spec.*`), and build directories (`node_modules/**`, `dist/**`, `.next/**`).
2. **Pass 1 & Step 1.5 (Config-First)**: Index all route handlers (Express, NestJS, Fastify, Next.js API/Server Actions), Message Queue consumers, and Template views; audit global configs (`package.json`, `.env*`, Helmet/CORS/CSRF, validation pipes) before Pass 2.
3. **Pass 2**: Perform targeted ±40-line bidirectional taint analysis in batches of 3–5 items (tracking via `todo`), writing candidate findings to `{RUN_DIR}/candidates-js.md`.
4. Initialize a dedicated run folder `.sast-agent/output/JS SAST Run {N+1} - {target_slug}/` (`RUN_DIR`) per `.github/instructions/output-run-management.instructions.md`, route `{RUN_DIR}/candidates-js.md` through `@sast-verifier` (sole writer of `{RUN_DIR}/findings.md`), and save all scan documents inside `{RUN_DIR}/`.

Do not modify application source code. All findings must reference real code evidence.
