---
name: resume-scan
description: Resume an interrupted SAST scan from the incomplete run folder's scan-progress.md. Use when asked to continue, resume, or pick up an incomplete security scan.
argument-hint: '[run-folder-name]'
user-invocable: true
disable-model-invocation: false
---

# Resume Interrupted SAST Scan

Resume an interrupted scan from its active run directory under `.sast-agent/output/` using `@sast-resume` (`.github/agents/sast-resume.agent.md`).

1. Locate the target incomplete run folder (`RUN_DIR`) under `.sast-agent/output/` (e.g., `SAST Run *`, `Java SAST Run *`, `JS SAST Run *`, `SQL Check Run *`) and inspect `{RUN_DIR}/scan-progress.md` to locate the first uncompleted item (`- [ ]`).
2. Resume Pass 1 or Pass 2 scanning using `@sast-java`, `@sast-js`, or `@sast-sql` in batches (passing `RUN_DIR`).
3. Route candidate findings through `@sast-verifier` (with `RUN_DIR`) to append verified findings to `{RUN_DIR}/findings.md`.
4. Update `{RUN_DIR}/scan-progress.md` status upon completion.
