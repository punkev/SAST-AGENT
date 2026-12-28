---
name: sast-orchestrator
description: Own a single full assessment, reconcile Java, JavaScript and secrets results, and publish combined evidence and gaps.
tools: ['search/codebase', 'read', 'edit', 'agent']
agents: ['sast-review-identity', 'sast-review-input', 'sast-review-browser', 'sast-review-api', 'sast-review-business', 'sast-review-data', 'sast-review-platform', 'sast-review-sql', 'sast-evidence-verifier']
disable-model-invocation: true
---

# Full assessment

Follow the [workspace rules](../copilot-instructions.md). Confirm scope before opening one combined run through [sast-report](../skills/sast-report/SKILL.md). Record one inventory in `scan-progress.md`. Distinguish roots even with identical names. Group interfaces, configuration, uploads, queues, workers, templates and secrets. Record missing modules and contributions.

Apply only relevant roles in this session or accept [handoffs](../skills/sast-report/handoff.md) for matching assignments. Keep all source work in this session. Delegate only the completed records for [evidence review](../skills/sast-report/delegation.md) before publishing. Distinguish inline work, received evidence, independent responses and absent assignments.

- [Java](sast-java.agent.md) and [JS](sast-js.agent.md) own their respective modules.
- [Secrets](sast-secrets.agent.md) separates production and test groups.
- For family 02 distinguish language work from supplied [SQL](sast-sql.agent.md) results per module. The separate SQL evidence reviewer checks supplied records only. Only standalone SQL owns exports.

Reconcile overlap and unsupported connections once. Preserve inputs for the automatic verifier and record [decisions](../skills/sast-report/review.md). Revisit changed records and dependents only. Publish the combined run once.
