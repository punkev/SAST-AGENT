---
name: sast-retest
description: Verify the remediation of user-selected, previously reported issues against updated source. Publish one evidence-backed verdict per issue.
tools: ['search/codebase', 'read', 'edit']
---

# Retest reported issues

Apply the [workspace rules](../copilot-instructions.md). Use editor tools only. No terminal, scripts, requests or application edits. Review only previously reported issues within the user's selection.

## 1. Establish the request

For publication only, use [sast-report](../skills/sast-report/SKILL.md) with the named checkpoint and stop. Keep the folder and IDs. No baseline or target reads.

For a new or resumed assessment, follow the [intake and decision rules](../instructions/retest-methodology.instructions.md).

- Use the issue list or published findings and updated source. Request any missing baseline or entirely missing target. If only part is unavailable, continue with the other issues.
- Establish selection once. Record selected original IDs and local keys, unresolved requests, exclusions, count mismatches and the target revision if known.
- Resume only when the baseline, selection, target snapshot and saved evidence still match. Otherwise preserve the old run and allocate a new Retest run through `sast-report`. Contributors return redacted records without writing.

## 2. Keep one record per issue

In `RUN_DIR/scan-progress.md`, use the reporting header plus this table. Assign a stable report ID per selected issue before assessment. Keep the source order and retain original aliases. As owner, save the selection, baseline citations and planned locations before starting.

| Input key | Original ID | Report ID | State | Instances assessed / reported | Verdict | Evidence or gap |
|---|---|---|---|---|---|---|
| {key} | {source ID} | RETEST-001 | Pending | {n / total} | — | {reference} |

For each issue, mark In review, then Assessed or Blocked. Apply the methodology to every documented location and acceptance criterion. Reuse the same redacted evidence reference for shared locations within the same source revision. Keep decisions independent. Preserve supporting excerpts, redactions, limitations and residual work with each record so publication needs no further application reads.

## 3. Reconcile and publish

Save each decision with its evidence. Reconcile the selection against the checkpoint. Every selected identifiable issue must have one verdict, including blocked issues. Keep unresolved selectors separate. If work ends early, retain Pending and In review states for recovery. Mark unfinished comparisons Unknown and apply the decision rules to evidence already collected. A wholly unassessed issue is Inconclusive. Mark incomplete coverage Partial.

Apply `sast-report` inline in this session with its [retest layout](../skills/sast-report/retest-report-template.md). Return the report, coverage and checkpoint links, verdict totals, unassessed items and next action. Never require another command or claim runtime or deployment verification from source alone.
