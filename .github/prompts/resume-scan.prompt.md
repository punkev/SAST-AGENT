---
agent: sast-resume
description: Resume an interrupted SAST scan from the target run folder's scan-progress.md.
---

# Resume Interrupted SAST Scan

Resume an interrupted scan from its active run directory under `.sast-agent/output/` using the `@sast-resume` agent.

1. Locate the target incomplete run folder (`RUN_DIR`) under `.sast-agent/output/` (e.g., `SAST Run *`, `Java SAST Run *`, `JS SAST Run *`, `SQL Check Run *`) and inspect `{RUN_DIR}/scan-progress.md` to locate the first uncompleted item (`- [ ]`).
2. Resume Pass 1 or Pass 2 scanning using `@sast-java`, `@sast-js`, or `@sast-sql` in batches (passing `RUN_DIR`).
3. Route findings through `@sast-verifier` (with `RUN_DIR`) and append to `{RUN_DIR}/findings.md`.
4. Update `{RUN_DIR}/scan-progress.md` status upon completion.
