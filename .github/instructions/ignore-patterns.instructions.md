---
applyTo: "**"
description: Master file exclusion mandate referencing .sast-agent/config/ignore-paths.yml as the single source of truth.
---

# SAST Master Ignore Mandate

**CRITICAL**: `.sast-agent/config/ignore-paths.yml` is the **single source of truth** for excluded files and directories. Before searching or reading target codebases, read `.sast-agent/config/ignore-paths.yml` and strictly exclude:

1. **Non-code assets**: media, images, audio, video, documents, spreadsheets, presentations, fonts, compiled binaries, and archives.
2. **Build outputs & caches**: `node_modules/`, `dist/`, `.next/`, `.nuxt/`, `target/`, `build/`, `out/`, `.gradle/`, `.git/`, lockfiles, `.min.*`, `.map`, and `.sast-agent/` state.
3. **Test suites, mocks & fixtures**:
   - **Code/SQL taint agents (`@sast-java`, `@sast-js`, `@sast-sql`, `@sast-orchestrator`)**: **EXCLUDE** all test/mock/fixture paths listed in `ignore-paths.yml` to avoid false positives and wasted context.
   - **Secrets scanner (`@sast-secrets`)**: **INCLUDE** test paths so leaked live credentials in tests are caught, but isolate them into Section 2 of `secrets-findings.md`.
4. **Security Config Exception (NEVER IGNORE)**: Always scan `application*.yml/properties`, `bootstrap*.yml/properties`, `SecurityConfig*.java`, `pom.xml`, `build.gradle*`, `package.json`, `.env*`, `tsconfig.json`, `web.xml`, and `server/app.*`.
