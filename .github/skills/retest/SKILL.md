---
name: retest
description: Verify all or selected previously reported issues against updated source and publish the retest report in this session.
user-invocable: true
disable-model-invocation: true
---

# Retest a reported issue list

Use the retest profile. Follow [sast-retest](../../agents/sast-retest.agent.md) in this session under the [workspace rules](../../copilot-instructions.md). Use the supplied `reported-issues.md`, `findings.md` or `secrets-findings.md` with the updated target. Include any prior verification record relevant to a suspected regression. A report-only retry needs just the named run.

- `/retest` uses every real issue in the handoff.
- `/retest Only: RI-003, F-012, "Public build label"` selects specific local keys, original references or exact titles.

Use editor tools only. Never run commands, scripts, tasks or requests. Keep inputs read-only. If the user has only a PDF, point to the [conversion prompt](../../../.sast-agent/templates/pdf-to-retest-prompts.md). For manual entry provide the [issue template](../../../.sast-agent/templates/retest-issue-template.md).

Apply [sast-report](../sast-report/SKILL.md) once as part of the workflow. Return the report links, verdict counts and gaps even for partial results.
