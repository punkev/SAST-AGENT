---
name: rescan
description: Re-run Pass 2 deep taint analysis across previously indexed surfaces in a brand-new sequential run folder without overwriting prior results. Use when asked to rescan or perform a second-pass SAST audit.
argument-hint: '[previous-run-folder]'
user-invocable: true
disable-model-invocation: false
---

# Rescan Source Code

Initiate a fresh rescan pass on the attached codebase using `@sast-resume` (`.github/agents/sast-resume.agent.md`) in rescan mode.

1. Locate the previous run folder under `.sast-agent/output/` and preserve the discovered inventory of controllers, routes, message listeners, and views from its `scan-progress.md`.
2. Initialize a **new** sequential run folder `.sast-agent/output/SAST Run {N+1} - {target_slug}/` (`NEW_RUN_DIR`) so the previous run folder remains untouched.
3. Write `{NEW_RUN_DIR}/scan-progress.md` with all progress checkboxes reset to unchecked (`- [ ]`).
4. Re-run Pass 2 deep bidirectional taint analysis with fresh evaluation via `@sast-orchestrator` (passing `NEW_RUN_DIR`) and save all new artifacts inside `{NEW_RUN_DIR}/`.
