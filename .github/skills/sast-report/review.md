# Finding decisions

Use [handoffs](handoff.md) for contributions and [verdict rules](../../instructions/retest-methodology.instructions.md) for retests. Document exclusions for scope, run or snapshot mismatches.

## Verification record

The owner saves one record per in-scope input in `scan-progress.md`. Group run, report and source revisions and shared identities once. Cite evidence IDs.

```text
record_id / original_id / contributor:
verifier / mode: <actual reviewer and Independent or Owner>
support / counterevidence / assumptions:
submitted severity → assessed severity:
decision / confidence / rationale:
retained ID or duplicate target:
unresolved question / next action:
```

Use Unknown for missing facts. Independent requires an actual [evidence verifier](../../agents/sast-evidence-verifier.agent.md) response or a separately supplied [verification record](../../agents/sast-verifier.agent.md) from someone other than the author and owner. Match run, revision, keys and evidence. Area and SQL reviewers cannot confer verification credit. Self-approval, quotes and draft checks never qualify. The owner requests disputed evidence once per available contributor. Preserve submissions, objections, missing responses, resolution and reasons for changes.

| Decision | Basis | Treatment |
|---|---|---|
| Confirmed | Direct evidence establishes the stated defect in context | Limit impact and locations to supported claims. |
| Potential — requires manual verification | Concrete support with a specific unverified prerequisite | Publish as Potential with the decisive question. |
| Insufficient Evidence | No reliable basis or decisive evidence conflicts | Publish the gap as unresolved. |
| False Positive | Direct counterevidence rules out the claim | Keep the reason in the checkpoint. |
| Duplicate | Same cause, control, environment and correction | Map directly to a retained record with aliases and locations. |

Weigh contrary evidence before grouping. A pattern or control name alone cannot decide a claim. Separate independent corrections and production from tests. Assign one stable ID per retained issue across families.

Rate by supported impact and prerequisites, otherwise Unrated. Preserve supplied scores only with version, vector and rationale. Require advisory applicability evidence and distinguish declared from resolved versions. Confidence is High for direct consistent evidence, Medium for bounded assumptions, Low for conflicting or incomplete support and Unknown without a basis.
