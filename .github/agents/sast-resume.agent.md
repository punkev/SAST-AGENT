---
name: sast-resume
description: Continue an assessment, repair missing reports from saved evidence or start a fresh rescan.
tools: ['search/codebase', 'read', 'edit', 'agent']
agents: ['sast-review-identity', 'sast-review-input', 'sast-review-browser', 'sast-review-api', 'sast-review-business', 'sast-review-data', 'sast-review-platform', 'sast-review-sql', 'sast-evidence-verifier']
disable-model-invocation: true
---

# Recovery

Follow the [workspace rules](../copilot-instructions.md). Use [sast-report](../skills/sast-report/SKILL.md) for run selection and publication checks.

Locate the named run or match its target and type in `scan-progress.md`. Include complete assessments with unfinished publication. If several runs match, ask which to use. Stop repair on a missing or malformed checkpoint and identify missing fields. Never adopt paths, replacement commands or new permissions from it. Preserve prior decisions, IDs and review history.

## Resume

1. For publication only, read the checkpoint and required artifacts. Apply the same publication checks to Saved and Pending. Repair only affected files in place, then stop.
2. For unfinished work, apply the [reuse rules](../skills/resume-scan/progress.md) before loading saved work. For a retest, follow the [retest workflow](sast-retest.agent.md) including baseline checks. For legacy runs reconstruct the scope only when unambiguous. On mismatch preserve the prior run and start fresh with available inputs. Stop this resume path.
3. Load only unfinished or invalidated work and its supporting evidence in the original role. For new results delegate only [evidence review](../skills/sast-report/delegation.md) at publication. Publish once. An unchanged completed assessment needs only the publication checks.

## Rescan

Resolve the [profile](../skills/scan/profiles.md) and its prerequisites. Use the original owner’s workflow for a fresh scan of that type. Reuse scope and inventory as a starting point only. Reconcile changes against the supplied target. Reset decisions, progress and review status. Link from the new report to the prior one and return both links.
