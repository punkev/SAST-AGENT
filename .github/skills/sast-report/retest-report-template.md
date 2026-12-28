# Retest report template

Write `RUN_DIR/retest-report.md` from saved redacted results. Apply the [decision rules](../../instructions/retest-methodology.instructions.md) and [publication checks](publication.md). Replace examples. Include every selected issue, even if blocked or unfinished. With zero matches keep summary, coverage, reason and limits. Omit index and details. Unmatched requests make the assessment Partial and receive no verdict.

## Opening

````markdown
# {Project} — Retest report

## Executive summary

{Request, changes, open issues, unknowns and first action.}

- Run and report revision: {run, revision and assessment date if available}
- Baseline: {original report, assessment date, revision, handoff and citations}
- Target: {current project, revision or snapshot, relevant environment and limits}
- Assessment: {Complete or Partial, with reason}
- Evidence review: {completed assignments / required, verifier, covered keys and remaining gaps}
- Draft review: {actual review mode, reviewer if applicable, scope and unresolved disagreements}
- Selection: {retest profile, all or exact request, whole-report total, extracted, selected, excluded and unresolved requests}
- Progress: {Assessed, Blocked, In review and Pending counts, assessed / reported locations and unknown totals}
- Outcomes: {Fixed count, confirmed open count with IDs, regressions within open, Unable to Verify count with IDs}

| Original severity | Fixed | Partially Fixed | Not Fixed | Regression Detected | Unable to Verify | Total |
|---|---:|---:|---:|---:|---:|---:|
| {one row per original label} | {n} | {n} | {n} | {n} | {n} | {n} |
| Total | {n} | {n} | {n} | {n} | {n} | {selected} |

### Coverage and unresolved requests

{Unmatched requests, pages, count discrepancies, exclusions, impact and missing evidence.}

{Counts by scope and coverage state, unresolved families and unmapped issues.}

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
- Review area and family: {original family IDs and applicable category tags, or Unmapped if unavailable}
- Affected scope: {reported components, locations and environments}
- Confidence: {level and evidence supporting it}

#### Original observation and required outcome

{Problem, historical impact, evidence, intended correction and criteria. Label derived criteria and attribute developer claims.}

#### Verification by location

| Location | Original reference → current reference | Required outcome | Result | Evidence or gap |
|---|---|---|---|---|
| {L1 or Issue-wide} | {cited locations, symbol or setting} | {criterion} | {Pass, Fail, Unknown or Not applicable} | {what the evidence establishes or why unavailable} |

#### Changes and supporting evidence

{Justify each match with cited paths, symbols, lines or evidence IDs. Give short redacted before and after excerpts. Explain omissions, conflicts or retirement. For regression cite the verified intervening correction and current failure of that requirement.}

#### Decision and remaining work

{Decisive evidence for this target, remaining impact, unresolved locations and next actions. Label proposals and give regression checks for verified fixes.}

- Expected outcome: {safe acceptance check and expected behavior}
- Observed outcome: {attributed supplied result with scope and date, or Not run — static review only}

[Back to issue index](#issue-index)
````

## Closing and review

End the report with `## Methodology and limitations`. State the source scope, comparison method, exclusions, evidence limits, runtime status and outstanding actions. Do not include credentials, raw requests or payloads. Never present a proposal as an observed change.

- Map each selected key once to a stable `RETEST-NNN` ID across checkpoint, index and ID-only headings. Preserve custom severities, Informational and Unrated.
- The four state counts and five verdict counts must each sum to selected issues. Confirmed open = Partially Fixed + Not Fixed + Regression Detected. Keep Unable to Verify separate.
- Check verdicts against evidence rows. Disclose unfinished work, unknown totals and unresolved requests. Distinguish verified empty baselines from failed selection. Saved reports may be Partial.
