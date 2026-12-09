---
agent: sast-orchestrator
description: Run a full end-to-end SAST audit (auto-detect stack, parallel taint + secrets scan, verification) into an isolated run folder.
---

# Run Full SAST Scan

Execute an end-to-end security audit on the attached source code folders using the `@sast-orchestrator` agent.

1. **Step 0**: Read `.sast-agent/config/ignore-paths.yml` and strictly ignore all media, document, font, binary, test, and build cache files.
2. **Step 1**: Automatically detect the project language (Java/JVM vs. Node.js/TypeScript vs. Polyglot) and framework ecosystem.
3. **Step 2**: Initialize a dedicated run folder `.sast-agent/output/SAST Run {N+1} - {target_slug}/` (`RUN_DIR`) per `.github/instructions/output-run-management.instructions.md` and index the attack surface in `{RUN_DIR}/scan-progress.md`.
4. **Step 3**: Dispatch code scanners (`@sast-java` / `@sast-js`, running Config-First Step 1.5 + Pass 2 taint into `{RUN_DIR}/candidates-*.md`) and `@sast-secrets` (`{RUN_DIR}/secrets-findings.md`) **in parallel** with `RUN_DIR`.
5. **Step 4**: Route `{RUN_DIR}/candidates-*.md` through `@sast-verifier` (sole writer of `{RUN_DIR}/findings.md`) to eliminate false positives, score CVSS v3.1, and build Burp PoCs.
6. **Step 5**: Finalize `{RUN_DIR}/scan-progress.md` and report all artifact links inside `{RUN_DIR}/`.

Do not modify application source code. Never invent unverified vulnerabilities.
