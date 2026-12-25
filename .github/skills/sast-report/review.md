# Evidence and review

Follow the [workspace rules](../../copilot-instructions.md). Use editor tools only. Redact whole sensitive values before sharing or saving anything. Never copy raw conversations.

## Contributions

Identify the run, report revision, target snapshot, assigned roots, components, families and contributor. State work completed, evidence and omissions even for zero findings. Silence leaves a gap.

For each record retain its original ID, environment, root-relative location, observation, relevant control, minimal redacted evidence, possible impact, correction and verification status. Separate observations from assumptions. Cite any runtime or deployment claim.

## Decisions

Only the owner writes `scan-progress.md`. Identify each input by contributor, root, source position and original ID. Preserve the mapping even for missing or repeated IDs.

Separate records explicitly outside the selected scope or snapshot before triage. Record their references and reasons as exclusions. Historical evidence alone cannot decide a current claim. If a current claim depends on uncertain provenance, keep it for review. Retests compare the two snapshots under their [verdict rules](../../instructions/retest-methodology.instructions.md).

For general assessments the owner or [verifier](../../agents/sast-verifier.agent.md) assigns one decision per in-scope record. The owner assigns stable report IDs. Until then, reference the retained input unambiguously.

| Decision | Required evidence | Treatment |
|---|---|---|
| Confirmed | Direct support for the stated observation | Publish only supported locations and impact. List location gaps. |
| Needs review | The claim depends on missing, conflicting or unverified facts | Publish the specific question and missing evidence. |
| Rejected | Direct counterevidence rules out the claim for this scope | Keep the reason and evidence in the checkpoint. |
| Duplicate | Same cause, affected control, environment and shared correction | Point directly to the retained record. Preserve aliases and locations. |

A named control alone cannot dismiss a claim. Resolve conflicts before grouping. Keep independently corrected copies and production versus test contexts distinct. No duplicate chains, cycles or links to rejected items.

Received records equal exclusions plus the four decision counts. Before publication, resolve duplicate references to retained IDs. Published IDs equal Confirmed plus Needs review. Count each retained ID once across families.

Rate severity from supported impact and prerequisites, otherwise Unrated. Preserve original retest labels. Keep a supplied score only with supported version, vector and rationale. Distinguish declared and resolved dependency versions. Require evidence for advisory applicability. Confidence is High for direct consistent support, Medium for bounded assumptions, Low for conflicting or incomplete support and Unknown without a basis.

## Draft review

Record expected and actual contributors. Attribute secondhand claims without crediting quoted people as participants. The owner checks the entire draft against the saved evidence and coverage. For an optional [independent check](../../agents/sast-report-reviewer.agent.md), share only redacted report material. No broader permissions, unrestricted substitutes or recursive delegation.

Record reviewer, run, revision, IDs or sections, Agree / Disagree / Insufficient evidence, reason and resolution. Changed evidence, scope or conclusions invalidate approval. Use **Independent report review** only for a separate response covering the entire current revision. Otherwise state **Partial review**, **Owner review only** or **Review unavailable** and why. Optional review cannot block publication or establish application behavior.
