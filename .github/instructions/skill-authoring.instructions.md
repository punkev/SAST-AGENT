---
applyTo: "**"
description: Mandatory rule for creating all future Copilot slash prompts and workflows as Agent Skills under .github/skills/.
---

# Skill Authoring Mandate (No Standalone Prompt Files)

When creating **any new slash command, prompt, or workflow** in this repository:
1. **NEVER** create standalone files under `.github/prompts/*.prompt.md`.
2. **ALWAYS** create an Agent Skill folder under `.github/skills/<skill-name>/SKILL.md` (following `agentskills.io` / VS Code Copilot Agent Skills).
3. **Required Frontmatter**:
   - `name`: lowercase alphanumeric + hyphens, matching the `<skill-name>` folder exactly.
   - `description`: concise explanation of what it does AND when Copilot should trigger it in Agent/Copilot mode.
   - `argument-hint`: input hint for `/` slash invocation.
   - `user-invocable: true` and `disable-model-invocation: false` (unless explicitly restricted to manual-only).
4. Delegate execution inside the `SKILL.md` body to the appropriate `@sast-*` agent and enforce `.github/instructions/output-run-management.instructions.md`.
