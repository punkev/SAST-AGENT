---
name: scan-java
description: Run a targeted Java / Spring / Apache Struts / Servlet two-pass SAST scan and verify findings via @sast-verifier. Use when asked to scan or security-audit a Java, Spring Boot, Struts 1/2, or JVM codebase.
argument-hint: '[java-project-folder]'
user-invocable: true
disable-model-invocation: false
---

# Scan Java Project

Execute a targeted Java / JVM SAST scan on the attached source code using `@sast-java` (`.github/agents/sast-java.agent.md`) and `@sast-verifier` (`.github/agents/sast-verifier.agent.md`).

1. Read `.sast-agent/config/ignore-paths.yml` and ignore all media, test suites (`src/test/**`), and build directories (`target/**`, `build/**`).
2. **Step 0 (Automatic Pre-Scan Gate)**: Unless invoked with an active `RUN_DIR`, reuse an existing `Java SAST Run *` with `Status: pre-scan-complete` or **automatically execute `.\scripts\pre-scan.cmd -Targets "<attached_paths>" -ScanType Java`** first before scanning code (falling back to manual `Java SAST Run {N+1}` + `search` only if unavailable/declined).
3. **Pass 1 (Seed-and-Delta) & Step 1.5 (Config-First)**: Seed from `{RUN_DIR}/pre-scan-index.json` (`hotspots[]`, `entryPoints[]`, `sinks[]`) and inspect `unmatchedHandlerFiles[]`. Audit global security configs (`application*.yml`, `SecurityConfig.java`, `struts*.xml`, `web.xml`, `pom.xml`/`build.gradle*`) before Pass 2.
4. **Pass 2**: Perform targeted ±40-line bidirectional taint and Flow C auth/IDOR analysis in batches of 3–4 items (tracking via `todo`), writing candidate findings to `{RUN_DIR}/candidates-java.md`.
5. Route `{RUN_DIR}/candidates-java.md` through `@sast-verifier` (sole writer of `{RUN_DIR}/findings.md`), auto-export JSON/SARIF via `scripts/export-findings.cmd`, and save all scan documents inside `{RUN_DIR}/`.

Do not modify application source code. All findings must reference real code evidence.
