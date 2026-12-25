# Retest report template

Use only the redacted results saved for this run. Follow the [decision rules](../../instructions/retest-methodology.instructions.md) and [review protocol](review.md). Write `RUN_DIR/retest-report.md`. Keep the opening first and repeat the detail block once per selected issue, including blocked and unfinished items. Escape supplied Markdown and remove all example text. For zero selected issues, keep the summary, coverage, reason and limitations. Omit the issue index, detail headings and sample rows. Unmatched requests make the assessment Partial. Assign verdicts only to matched issues.

## Opening

````markdown
# {Project} — Retest report

## Executive summary

{What was requested, what changed, which issues remain open, what could not be verified and the highest-priority next action.}

- Run and report revision: {run, revision and assessment date if available}
- Baseline: {original report, assessment date, revision, handoff and citations}
- Target: {current project, revision or snapshot, relevant environment and limits}
- Assessment: {Complete or Partial, with reason}
- Review: {actual review mode, reviewer if applicable, scope and unresolved disagreements}
- Selection: {all or exact request, whole-report total, extracted, selected, excluded and unresolved requests}
- Progress: {Assessed, Blocked, In review and Pending counts, assessed / reported locations and unknown totals}
- Outcomes: {Fixed count, confirmed open count with IDs, Inconclusive count with IDs}

| Original severity | Fixed | Partially fixed | Not fixed | Inconclusive | Total |
|---|---:|---:|---:|---:|---:|
| {one row per original label} | {n} | {n} | {n} | {n} | {n} |
| Total | {n} | {n} | {n} | {n} | {selected} |

### Coverage and unresolved requests

{Requested references without a unique match, affected pages, count discrepancies, exclusions and their effect. Identify the evidence needed to finish.}

{Known in-scope families and counts for Reviewed, Partial, Needs external evidence, Not reviewed and Not applicable. Include excluded and undetermined counts, incomplete scope and unmapped issues.}

[Coverage](coverage.md) · [Checkpoint](scan-progress.md)

### Issue index

| Issue | Input key | Original reference | Title | Original severity | State | Verdict | Locations assessed / reported | Next action |
|---|---|---|---|---|---|---|---|---|
| [RETEST-001](#retest-001) | {key} | {ID or Not provided} | {title} | {label} | {state} | {verdict} | {count} | {action} |

## Issue details
````

## Detail block

````markdown
### RETEST-001

**{Issue name}** · **{verdict}** · {state}

- Original issue: {local key, original ID, baseline status if supplied and page or section}
- Original severity and classification: {label, reported rationale, type, CWE or score if provided}
- Affected scope: {reported components, locations and environments}
- Confidence: {level and evidence supporting it}

#### Original observation and required outcome

{Describe the reported problem, historical impact, original evidence, expected correction and required criteria. Attribute any developer claim separately. Identify derived criteria.}

#### Verification by location

| Location | Original reference → current reference | Required outcome | Result | Evidence or gap |
|---|---|---|---|---|
| {L1 or Issue-wide} | {cited locations, symbol or setting} | {criterion} | {Pass, Fail, Unknown or Not applicable} | {what the evidence establishes or why unavailable} |

#### Changes and supporting evidence

{Explain how each location was matched and what the comparison shows. Cite original and current paths, symbols, lines or evidence identifiers. Include short, redacted original and actual corrected or remaining excerpts when available. Explain omissions, conflicts or retirement evidence.}

#### Decision and remaining work

{Explain which results determine the verdict, what is verified for this target, residual impact, unresolved locations and dependencies. Distinguish historical impact from current risk.}

{Give the next correction or evidence needed for each remaining gap. Label any suggested code as proposed. For a verified correction, describe how to guard against regression.}

- Expected outcome: {safe acceptance check and expected behavior}
- Observed outcome: {attributed supplied result with scope and date, or Not run — static review only}

[Back to issue index](#issue-index)
````

## Closing and review

End the report with `## Methodology and limitations`. State the source scope, comparison method, exclusions, evidence limits, runtime status and outstanding actions. Do not include credentials, raw requests or payloads. Never present a proposal as an observed change.

Before saving, check the following.

- Every selected key maps to exactly one stable `RETEST-NNN` ID in the checkpoint, index and details. Use headings containing only the ID for reliable anchors. Multiple locations or repeated selectors do not add issues. Unmatched requests have no invented detail or verdict.
- All four state counts sum to selected issues. All four verdict counts independently sum to the same total. Confirmed open equals Partially fixed plus Not fixed. Keep Inconclusive visible and separate. Preserve Informational, custom labels and Unrated. Each issue counts once in its original severity row, including Fixed.
- Reconcile each verdict with its evidence rows. For unfinished work, state what remains unchecked. Preserve unknown totals and unresolved requests. Explicitly distinguish a verified empty baseline from a selection that could not be resolved.
- Verify links, location counts, redaction, coverage, limitations and review mode against this revision. A report can be Saved while the assessment is Partial.
