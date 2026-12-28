# Reusing work

The owner keeps one compact register in `scan-progress.md`. Use the existing inventory or retest table. Store shared values once.

- Match target, root identities, source snapshot, profile, selected modules and families, exclusions and relevant rules. For changes-only include both revisions and the change list. For retest include baseline, selection and criteria.
- For each item keep a stable root-relative key, contributor, state, evidence IDs, dependent record IDs, gap and next item. Use existing retest states. For scans use Pending, In review, Complete or Blocked. Record a completed zero explicitly. Save changed rows after each batch, including interrupted work.
- For a matching run resume outstanding rows only. Use a stored observation only when its reference resolves to the same input. Track shared references across modules. An identical replay changes neither revision nor approvals. Resume only outstanding [review assignments](../sast-report/delegation.md) for the same evidence and revision.
- Within the same snapshot, changed or withdrawn evidence reopens all dependent records, aliases and coverage rows. Preserve old citations as history only. Follow dependencies through shared references. If links are incomplete reopen the affected scope conservatively. Advance the report revision once per changed batch and clear stale approvals and checks.
- A different or unverifiable snapshot, selection or baseline requires a fresh assessment. Carry forward planning information only. Preserve the prior report. Two Unknown values cannot establish a match.
- Rebuild affected details and derived totals, index, coverage, review labels and exports. Keep unaffected details and IDs stable. Recheck all outputs under the [publication rules](../sast-report/publication.md). A publication-only repair uses saved evidence without comparing source snapshots.
