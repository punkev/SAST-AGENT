---
name: sast-retest
description: Verify the remediation of user-selected, previously reported issues against updated source. Publish one evidence-backed verdict per issue.
tools: ['search/codebase', 'read', 'edit', 'agent']
agents: ['sast-review-identity', 'sast-review-input', 'sast-review-browser', 'sast-review-api', 'sast-review-business', 'sast-review-data', 'sast-review-platform', 'sast-review-sql', 'sast-evidence-verifier']
disable-model-invocation: true
---

# Retest reported issues

Apply the [workspace rules](../copilot-instructions.md). Review only selected original issues.

## 1. Establish the request

For publication only, use [sast-report](../skills/sast-report/SKILL.md) with the named checkpoint and stop. Keep the folder and IDs. No baseline or target reads.

For assessments, apply the [intake and decision rules](../instructions/retest-methodology.instructions.md).

- Require an issue list or published findings and updated source. Ask for either missing input. Keep cited intervening verification. Continue where partial material permits.
- Establish selection once. Record selected original IDs and local keys, unresolved requests, exclusions, count mismatches and the target revision if known.
- Resume only when the baseline, selection, target snapshot and saved evidence still match. Otherwise preserve the old run and allocate a new Retest run through `sast-report`. Contributors return a [handoff](../skills/sast-report/handoff.md) and stop.

## 2. Keep one record per issue

In `RUN_DIR/scan-progress.md`, use the reporting header plus this table. Assign a stable report ID per selected issue before assessment. Keep the source order and retain original aliases. As owner, save the selection, baseline citations and planned locations before starting.

| Input key | Original ID | Report ID | State | Instances assessed / reported | Verdict | Evidence or gap |
|---|---|---|---|---|---|---|
| {key} | {source ID} | RETEST-001 | Pending | {n / total} | — | {reference} |

Mark each issue In review, then Assessed or Blocked. Compare each instance and required criterion. Reuse redacted evidence references within a snapshot. Record who assessed each issue, supporting and contrary evidence, gaps and remaining work. Credit independent verification only for a separate response on the same issue, evidence and revision from someone other than the author and owner.

## 3. Reconcile and publish

Reconcile one verdict per selected issue with the checkpoint. Keep unresolved requests separate. If work ends early, retain Pending and In review states for recovery. Mark unfinished comparisons Unknown and apply the decision rules to evidence already collected. A wholly unassessed issue is Unable to Verify. Mark incomplete coverage Partial.

As owner, delegate only [evidence review](../skills/sast-report/delegation.md) for selected records before publication. Publish inline with the [retest layout](../skills/sast-report/retest-report-template.md) and shared checks. Include verdict totals and unassessed items. Source alone cannot verify runtime or deployment.
