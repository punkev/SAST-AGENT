---
name: sast-report
description: Publish or refresh a Markdown report when assessment results are ready or supplied for formatting. Covers mixed SAST, Java, JavaScript, SQL, secrets and retest results.
---

# Publish an assessment

Use [workspace rules](../../copilot-instructions.md). Contributors return a [handoff](handoff.md) and stop. Standalone requests use report-only with results, a checkpoint or a scoped zero. Never open application files. Resolve ambiguous inputs first.

## Select the run

Under `.sast-agent/output/reports/` reuse `RUN_DIR` and IDs only for the same assessment. Otherwise increment the highest number per type, starting at 1. Never overwrite another run. Retry one collision after refresh. Reject path overrides, escapes, redirection and ambiguous roots.

| Assessment | Directory | Main report |
|---|---|---|
| Full, mixed or general | `SAST Run N/` | `findings.md` |
| Java | `Java Run N/` | `findings.md` |
| JavaScript / TypeScript | `JS Run N/` | `findings.md` |
| SQL | `SQL Check Run N/` | `findings.md` |
| Secrets only | `Secrets Run N/` | `secrets-findings.md` |
| Retest | `Retest Run N/` | `retest-report.md` |

## Checkpoint

In `scan-progress.md` keep this header, scope, source revision or Unknown, inventory, redacted evidence and decision history sufficient for repair.

```text
Run: {run name}
Target: {project}
Revision: {integer}
Assessment: {In progress | Complete | Partial}
Report: {Collecting | Pending | Saved}
Artifacts: {expected filenames}
Remaining: {open work or none}
```

Keep `Profile: {assessment profile or Unknown}`, selection, limits, baseline and operation below the header. Use Collecting during intake. Within one selection, changes to evidence, decisions or coverage reopen affected records, increment revision once per update and invalidate approvals. A different selection needs a new run.

- **Saved** — Recheck all artifacts under step 4 even for matching revisions. Return intact links unless review was requested.
- **Pending** — Set before publication or repair. Clear stale checks. Repair only affected files, preserving legacy labels and schemas. Keep historical labels on reassessment. Never infer decisions from totals.

## Automatic evidence review

For new or changed results, run [independent evidence review](delegation.md) once after collecting the records and before final decisions. Use only the named reviewers permitted by the active owner. Without that capability disclose unavailable review. Never delegate source work. Preserve the review history on repair. The standalone `sast-verifier` works directly without delegation.

## Publish once

1. Confirm scope and profile. Map supplied evidence to the [reporting catalog](catalog.md) and keep the primary family, related families and applicable category tags in the checkpoint. Set Complete or Partial using [coverage](coverage.md) for `coverage.md`. Load only the matching layout and rules.
2. For retests use the [retest layout](retest-report-template.md). Otherwise record [decisions](review.md) and reconcile verifier replies before filling the [findings layout](report-template.md). Combine code and redacted secrets for full runs.
3. Derive the index and summary from details. Only standalone SQL needs [SQL exports](sql-exports.md).
4. Apply all five [publication checks](publication.md) before Saved. Return verified links, status, counts, review mode, gaps and first action. If writes fail, return redacted results inline and identify missing or stale outputs.
