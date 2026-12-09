---
agent: sast-java
description: Run a targeted Java / Spring Boot two-pass SAST scan and verify findings via @sast-verifier.
---

# Scan Java Project

Execute a targeted Java / Spring SAST scan on the attached source code using `@sast-java` and `@sast-verifier`.

1. Read `.sast-agent/config/ignore-paths.yml` and ignore all media, test suites (`src/test/**`), and build directories (`target/**`, `build/**`).
2. **Pass 1 & Step 1.5 (Config-First)**: Index all REST/WebFlux endpoints, Message Queue listeners, Schedulers, and Template Views; audit global security configs (`application*.yml`, `SecurityConfig.java`, filters, `pom.xml`/`build.gradle*`) before Pass 2.
3. **Pass 2**: Perform targeted ±40-line bidirectional taint analysis in batches of 3–4 items (tracking via `todo`), writing candidate findings to `{RUN_DIR}/candidates-java.md`.
4. Initialize a dedicated run folder `.sast-agent/output/Java SAST Run {N+1} - {target_slug}/` (`RUN_DIR`) per `.github/instructions/output-run-management.instructions.md`, route `{RUN_DIR}/candidates-java.md` through `@sast-verifier` (sole writer of `{RUN_DIR}/findings.md`), and save all scan documents inside `{RUN_DIR}/`.

Do not modify application source code. All findings must reference real code evidence.
