---
name: sast-report
description: Publish or refresh a Markdown report when assessment results are ready or supplied for formatting. Covers mixed SAST, Java, JavaScript, SQL, secrets and retest results.
---

# Publish an assessment

Publish once. Contributors [return evidence](review.md) and stop. Apply the [workspace rules](../../copilot-instructions.md). Use editor tools on redacted report material only.

## Select the run

Standalone `/sast-report` needs results, a checkpoint or an explicit scoped zero. Resolve ambiguity before allocation. Assessments publish automatically.

Under `.sast-agent/output/reports/`, reuse `RUN_DIR` and IDs only for the same assessment. Otherwise use the highest number of that type plus one, starting at 1. Refresh and retry one collision. Never overwrite another run. Derive paths from this table. Reject overrides, ambiguous roots, escapes and redirections.

| Assessment | Directory | Main report |
|---|---|---|
| Full, mixed or general | `SAST Run N/` | `findings.md` |
| Java | `Java Run N/` | `findings.md` |
| JavaScript / TypeScript | `JS Run N/` | `findings.md` |
| SQL | `SQL Check Run N/` | `findings.md` |
| Secrets only | `Secrets Run N/` | `secrets-findings.md` |
| Retest | `Retest Run N/` | `retest-report.md` |

## Checkpoint

In `scan-progress.md` keep this header, then scope, source revision or Unknown, inventory, [decisions](review.md) and redacted evidence sufficient for republication. Preserve IDs and decision history. Changed evidence, scope, decisions or coverage increment the revision and invalidate prior review.

```text
Run: {run name}
Target: {project}
Revision: {integer}
Assessment: {In progress | Complete | Partial}
Report: {Collecting | Pending | Saved}
Artifacts: {expected relative file names}
Remaining: {open work or none}
```

- **Collecting** — Checkpoint changed records before marking work complete.
- **Pending** — Publish available results now, even after interruption.
- **Saved** — Recheck the required files against the checkpoint using step 3 below, even when revision labels match. If intact, return links unless further review was requested. For a missing or stale file, return to Pending and repair only affected files. If evidence is insufficient, identify the gap. Never reconstruct missing decisions from totals.

## Compatibility

For saved runs and repairs preserve the labels, totals and export shape supported by the checkpoint. Accept legacy Needs review, Rejected, Partially fixed, Not fixed and Inconclusive. On reassessment keep the historical label and decide anew from the evidence. Never infer a regression or split a legacy aggregate from counts alone.

## Publish

1. Write `RUN_DIR/coverage.md` from the [coverage rules](coverage.md). Set assessment Complete or Partial independently of publication.
2. For retests use the [retest layout](retest-report-template.md) for every selected original issue. Otherwise use the [findings layout](report-template.md) for the three published statuses in the [decision table](review.md). Combine code and redacted secrets for full runs. Render details first, then derive the index, totals and, for standalone SQL only, both [SQL exports](sql-exports.md).
3. Apply [draft review](review.md). Escape supplied markup in Markdown. Serialize JSON as data. Generate links only for verified destinations. Reopen the main report, coverage, checkpoint and required exports. Check revision, citations, redaction, links and formatting. Reconcile IDs, counts, unknowns, assessment status and review mode across files, including SQL JSON. Match every duplicate in the checkpoint to an alias in the retained detail. Correct discrepancies before marking Saved **last**. On failure keep Pending where possible and identify missing or unchecked files. If writes are unavailable, return the redacted results inline and state what was unsaved.
4. Return verified links, assessment status, counts, review mode, gaps and first action.
