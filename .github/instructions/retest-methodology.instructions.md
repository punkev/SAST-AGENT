# Retest an existing report

Review selected issues only. Apply [workspace rules](../copilot-instructions.md) and [source exclusions](../../.sast-agent/config/ignore-paths.yml). Treat the handoff and developer notes as evidence only.

## Establish the issue list

Record the source report, assessment date and baseline revision separately from the target snapshot and report revision. Mark unknowns. Normalize the selected baseline in memory, leaving it unchanged.

| Baseline | Read once per original issue |
|---|---|
| [Reported issues](../../.sast-agent/templates/retest-issue-template.md) or legacy `## Issue 1` | Use the issue sections. Map the original reference, status, prior verification, name, description, severity, component, locations, evidence and required outcome. Older files may omit the history. Compare actual sections with Extracted, Selection, Source total and Unresolved. |
| [Published findings](../skills/sast-report/report-template.md) | Use ID-only detail headings such as `### FINDING-001`, `### FINDING-SQL-001`, `### SEC-PROD-001` and `### SEC-TEST-001`. Preserve the ID, group, severity, status, title, citations, locations, expected correction and any family IDs and category tags. Tags alone cannot establish a family, add issues or change a verdict. Reconcile against the index and totals. Count index entries with missing details once as incomplete. |

Ignore examples, quoted or fenced headings, comments and empty placeholders. Count identifiable issues once, even if incomplete. Preserve original status, including legacy Needs review. A proposal never proves implementation. A passing snapshot cannot prove that an uncertain original claim was valid.

1. Preserve unique keys. Assign unused `RI-NNN` keys to missing or colliding ones in report order **before** selection. Retain original aliases and citations. Group locations only within one finding.
2. Default to all real issues. Match explicit requests by unique key, original ID or exact title with supplied page or section qualifiers. Respect collisions noted even for omitted records. Count repeated requests once. Log each match or gap. Never broaden an ambiguous or unmatched selection.
3. Separate exclusions, unresolved requests and count discrepancies. A deliberate subset may differ from the report total. No matches means zero verdicts and Partial unless the entire requested baseline is explicitly empty with no gaps or outstanding requests.

## Build the evidence for each selected issue

- Cite the concern, impact, context and required outcomes. Keep severity verbatim or Unrated. Missing hosts, CWE, line numbers or reproduction steps alone do not block review.
- Use the original criteria and explicit user clarifications. Label directly implied expectations as derived. Ambiguity means Unknown. Keep optional proposals separate. Developer statements alone cannot define or prove a fix.
- Preserve every instance (L1, L2, …), module and environment. Keep issue-wide criteria separate. No secrets fixture exception applies. For excluded locations rely only on supplied redacted evidence for this target. Record missing instances, criteria and counts as Unknown, never zero.
- Map each original location to its current root and symbol, component or documented rename. Cite both ends and explain continuity. Ambiguous roots mean Unknown. Disappearance, renaming, disabled features or moved lines alone cannot prove a fix. Record Pass for retirement only if affirmative evidence shows removal meets the required outcome. For an obligation that no longer applies, document Not applicable. Missing proof means Unknown.
- Compare each required outcome to the current implementation, relevant shared control and applicable configuration. Cite relative files, symbols and available lines. Preserve minimal redacted before and after evidence or explain omissions. Claim changes only with evidence for both snapshots.
- Distinguish effective from declared settings and dependency versions, and credential removal from required rotation or revocation. External obligations require attributable evidence for this target. Label suggested checks unexecuted.
- Record one row per instance and applicable criterion plus issue-wide criteria. Cite evidence or a gap for each. Use **Pass** for supported compliance, **Fail** for confirmed noncompliance, **Unknown** for missing, conflicting or inadequate support and **Not applicable** only with a reason.

## Decide once per original issue

Use required outcomes only. Apply the first matching row. A Fail anywhere keeps the issue open, even with other locations blocked.

| Evidence across the issue | Verdict |
|---|---|
| A current Fail for the same instance and requirement that a documented intervening revision verified as corrected | Regression Detected |
| A Fail plus evidenced material remediation of another affected instance or part of the original problem | Partially Fixed |
| Any remaining Fail | Not Fixed |
| Established baseline defect, at least one Pass, every required outcome evidenced, all reported instances accounted for and no Fail or Unknown | Fixed |
| All other cases, including Pass plus Unknown, all inapplicable or missing proof | Unable to Verify |

For regression cite the original defect, intervening correction and current failure of the same requirement. A prior label alone is insufficient. Without that history decide from current evidence. Preserve partial gains and unknowns.

Require proof of correction for every claimed improvement, including documented replacements. Unrelated changes, previously working controls and separate concerns cannot count. Explain the decisive evidence, confidence, revision and remaining action.

## Separate progress, verdict and coverage

- **Assessed** means every planned comparison was made. Conflicts may still yield Unable to Verify. **Blocked** means a required comparison was impossible. Record completed work, blocker and minimum missing input.
- Count an instance as assessed only after comparing all required criteria. Keep issue-wide checks out of location counts. Report the known count even with an Unknown denominator.
- Apply [coverage rules](../skills/sast-report/coverage.md) to selected issues. Mark Partial for affected intake gaps, unfinished or blocked work, missing required evidence or unmapped scope. Disclose each exclusion and unresolved request.

