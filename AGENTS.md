# SAST-AGENT Workspace Rules & Memory

Persistent conventions for all AI coding agents (GitHub Copilot, Antigravity, Codex) modifying or extending this repository:

1. **Prompts Must Be Agent Skills (`.github/skills/<skill-name>/SKILL.md`)**:
   - All slash commands and reusable prompts live under `.github/skills/<skill-name>/SKILL.md` (NOT `.github/prompts/*.prompt.md`).
   - Any new prompt or workflow requested in the future **MUST** be created as `.github/skills/<new-skill>/SKILL.md` with `name` matching the folder name, `description` describing when Copilot Agent mode should trigger it, `argument-hint`, `user-invocable: true`, and `disable-model-invocation: false`.
   - Also register new skills in `.github/copilot-instructions.md` and `README.md`.
2. **Agent Tools Standard**:
   - All `.github/agents/*.agent.md` files use `tools: ['read', 'agent', 'edit', 'search', 'todo', 'execute']` so entry/report agents automatically run `scripts/pre-scan.cmd` (before scanning) and `scripts/export-findings.cmd` (after reporting).
3. **Per-Run Output Isolation**:
   - Every scan/retest saves all artifacts inside its own sequential `{RUN_DIR}` under `.sast-agent/output/` per `.github/instructions/output-run-management.instructions.md`.
4. **Never Modify Target Application Source Code**:
   - Scanners and retest agents are strictly read-only on analyzed application codebases.
