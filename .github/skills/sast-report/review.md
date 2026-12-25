# Evidence and review

Apply the [workspace rules](../../copilot-instructions.md). Share minimal redacted evidence, never raw conversations.

## Contributions

Identify run, report revision, target snapshot, contributor, assigned roots, components and families. Return work completed, evidence and omissions even for zero results. Silence leaves a gap.

Identify each record by contributor, root, position and original ID. Preserve environment, source citations, observation, control, impact, correction and verification status. Separate claims from facts. Cite runtime or deployment claims. For an observation spanning modules, identify the supplied evidence for each connection and flag missing links.

## Decisions

Separate out-of-scope or older records with reasons. Uncertain provenance alone cannot exclude a current claim. For retests use the [verdict rules](../../instructions/retest-methodology.instructions.md) instead.

For general assessments the owner or [verifier](../../agents/sast-verifier.agent.md) decides each in-scope record. Check contrary evidence before grouping. A pattern, named control, classification or contributor's rating cannot decide a claim alone.

| Decision | Basis | Treatment |
|---|---|---|
| Confirmed | Direct evidence establishes the stated defect in this context | Publish only supported locations and impact. List location gaps. |
| Potential — requires manual verification | Concrete evidence supports a plausible claim, but a specific prerequisite remains unverified | Publish as Potential and name the decisive check. |
| Insufficient Evidence | No reliable basis to evaluate the claim, or decisive evidence conflicts | Publish as unresolved. Specify what is missing or disputed. |
| False Positive | Direct evidence rules out the claim for this scope | Keep counterevidence in the checkpoint. |
| Duplicate | Same cause, affected control, environment and shared correction | Retain aliases and locations. Map directly to a published record. |

Keep independently corrected copies and production versus test contexts distinct. No duplicate chains or cycles. The owner maps retained records to stable report IDs, including when original IDs collide.

Received = exclusions + all five decision counts. Published = Confirmed + Potential + Insufficient Evidence. Count each retained ID once across families. Only Confirmed contributes to confirmed risk totals. Use **Potential** as the short status in tables and exports. Unresolved entries never imply an observed vulnerability or an evidenced zero.

Rate severity by supported impact and prerequisites, otherwise Unrated. Preserve retest labels. Keep a supplied score only with a supported version, vector and rationale. Distinguish declared from resolved dependencies and require evidence of advisory applicability. Confidence is High for direct consistent support, Medium for bounded assumptions, Low for conflicting or incomplete support and Unknown without a basis.

## Draft review

The owner checks the entire draft against saved evidence and coverage. Record expected and actual contributors. Attribute secondhand claims without crediting quoted people as participants. A [report reviewer](../../agents/sast-report-reviewer.agent.md) checks only redacted material.

Record reviewer, run, revision, IDs or sections, Agree / Disagree / Insufficient evidence, reason and resolution. Changed evidence, scope or conclusions invalidate approval. Use **Independent report review** only for a separate response covering this entire revision. Otherwise state **Partial review**, **Owner review only** or **Review unavailable** and why. Optional review cannot block publication or establish application behavior.
