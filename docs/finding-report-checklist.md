# What belongs in a SAST finding

Use this checklist to write or review one finding, starting with its name and ending with the evidence needed to close it. The sections follow a reader's questions. Use the [findings layout](../.github/skills/sast-report/report-template.md) or the [retest layout](../.github/skills/sast-report/retest-report-template.md) for publication. This checklist is a reference for readers and reviewers.

| Label | Meaning |
|---|---|
| Current | The report template already asks for this information, sometimes within a paragraph. |
| Conditional | The template calls for this when the issue type or available evidence supports it. |
| Record | The [reporting skill](../.github/skills/sast-report/SKILL.md) or [review protocol](../.github/skills/sast-report/review.md) tracks this in the summary, coverage file or checkpoint. Link to it when useful. |
| Suggested | Additional detail that can help a developer, reviewer, manager or auditor. It is not a required field in the current template. |

## 1. Issue name and identity

| Include | What the reader needs | Label |
|---|---|---|
| Issue name | A short title naming the defect and affected feature. Example — “Build number appears in the public product label.” | Current |
| Finding ID | Stable anchor such as `FINDING-001`. Keep it unchanged across revisions of the same run. | Current |
| Affected component | Application feature, module, service, endpoint, worker, library or configuration. | Current |
| One-line finding | State what happened, why it matters and which behavior needs to change. | Suggested |
| Finding family | Name the primary area and family, related family IDs and applicable [category tags](web-security-coverage.md). Count the finding once. | Current |
| Original references | Source finding ID, external report reference, previous assessment or earlier retest. | Conditional |
| Aliases and duplicate IDs | Map repeated observations to one canonical finding. Keep independently fixable problems separate. | Record |
| Stable tracking key | A durable cross-run identifier or ticket link that survives moved files and renamed methods. | Suggested |
| Lifecycle | New, previously known, recurring, reopened or resolved. Record first and last observed revisions. | Suggested |

## 2. Issue description

| Include | What the reader needs | Label |
|---|---|---|
| Plain-language description | Explain the defect without requiring knowledge of the framework or security terminology. | Current |
| Expected behavior | What the application or control should guarantee. | Current |
| Actual behavior | What the reviewed code or supplied runtime evidence demonstrates. | Current |
| Security consequence | The boundary, asset or guarantee affected by the difference. | Current |
| Root cause | Explain the coding or design decision behind the behavior. Separate evidence from a proposed explanation. | Suggested |
| Triggering conditions | The relevant user role, state, configuration, environment or feature flag. | Conditional |
| Scope limits | What is known to be affected, known to be unaffected and still unknown. | Suggested |
| Requirement | Product rule, security requirement or architecture decision that defines correct behavior. | Suggested |

## 3. Discovery and supporting evidence

| Include | What the reader needs | Label |
|---|---|---|
| How it was found | Review method and the specific observation that led to the finding. | Current |
| Evidence source | Contributing agent, supplied assessment, review note or test result. | Current |
| Evidence type | Distinguish source inspection, configuration review, supplied test evidence and inferred behavior. | Current |
| Primary evidence | Smallest excerpt or observation sufficient to substantiate the claim. | Current |
| Supporting evidence | Referenced file, related observation, redacted log, screenshot or test artifact when available. | Conditional |
| Control assessment | What protection exists, how it applies and what remains insufficient or uncertain. | Current |
| Alternative explanations | Plausible benign explanations, contrary evidence and why the reviewer accepted or rejected them. | Record |
| Detection reference | Existing rule ID, checklist item, tool version or reviewer note, if supplied. | Suggested |
| Evidence timestamp and revision | When evidence was collected, which version it describes and whether it may be stale. | Suggested |
| Missing evidence | Specific unavailable information, its effect on the conclusion and the question it would resolve. | Current |
| Redaction | Identify where sensitive values were removed. Use `[REDACTED]` for the full value in every artifact. | Current |

## 4. Source location and affected instances

| Include | What the reader needs | Label |
|---|---|---|
| Source location | Project-relative file path, exact start and end lines and a clickable link where available. | Current |
| Code symbol | Package, class, method, function, handler or configuration key and its role. | Current |
| All affected locations | List each distinct occurrence with its own evidence. Keep one finding if one underlying correction addresses them together. | Current |
| Entry point | Relevant route and method, event, job, message, user action or configuration source. | Conditional |
| Repository identity | Repository, module, branch, commit SHA, tag and a revision-pinned link if available. | Suggested |
| Environment | Affected release, build, deployment environment and whether deployment was verified. | Suggested |
| Technology context | Language, framework, runtime, relevant dependency and version, where material. | Suggested |
| Instance count | Count affected occurrences separately from unique findings. | Suggested |
| Location history | Moved, renamed, removed or unavailable files, including corresponding current locations on a retest. | Conditional |

## 5. Source code analysis

For a multi-file finding, a compact trace is often clearer than several disconnected excerpts.

| Stage | File and lines | Symbol | What the code does | Protection or uncertainty |
|---|---|---|---|---|
| Entry | Source reference | Function or handler | Where the relevant value or decision originates | Supported assumptions |
| Processing | Source reference | Service or helper | How data or state changes | Relevant checks |
| Affected operation | Source reference | Method or setting | Where the behavior matters | Observed result or gap |

Use as many or as few rows as the evidence requires. Do not invent an HTTP path for a configuration, dependency or secrets finding.

| Include | What the reader needs | Label |
|---|---|---|
| Vulnerable or affected code | Minimal verbatim language-tagged excerpt, exact location and necessary redactions. | Current |
| Explanation of the excerpt | Identify which expression, decision, setting or omission matters and why. | Current |
| Data or control flow | Cite each documented transition from origin through intermediate calls to the relevant operation. | Conditional |
| Reachability | Explain what connects the affected operation to an actual feature and which connections remain inferred. | Conditional |
| Existing controls | Relevant middleware, validation, authorization, encoding, binding or other safeguards and their documented effects. | Conditional |
| Trust boundary | Which component or identity supplies the data, which component relies on it and where responsibility changes. | Suggested |
| State and timing | Relevant lifecycle, persistence, transaction, retry or ordering assumptions. | Suggested |
| Configuration dependencies | Runtime settings, external policies or deployment assumptions needed to interpret the code. | Suggested |
| Diagram | Use documented nodes only. Use a Mermaid flowchart for SQL only when the relationships are evidenced. | Conditional |
| Missing control | Show the surrounding code or configuration that supports the conclusion. Explain the limits of any claim based on absence. | Conditional |

## 6. Classification, severity and confidence

| Include | What the reader needs | Label |
|---|---|---|
| Severity | Critical, High, Medium, Low, Informational or Unrated. | Current |
| Severity justification | Explain impact, exposure, prerequisites and any mitigating controls. | Current |
| Verification record | Identify the contributor and reviewer, review mode, submitted and assessed severity, reason for any change and outstanding question. | Record |
| Review status | Confirmed, Potential (manual verification required) or Insufficient Evidence. The checkpoint also accounts for False Positive and Duplicate. | Current |
| Confidence | High, Medium, Low or Unknown, with the evidence supporting that rating. | Current |
| Classification | Supported CWE ID and name, OWASP category and relevant edition. | Conditional |
| CVSS | Retain a supplied and supported score with its vector, version and rationale. Omit unsupported values. | Conditional |
| Risk assumptions | Which scoring decisions depend on access, environment, user interaction or other unknown conditions. | Suggested |
| Business priority | Fix order, urgency, service criticality, reach and explanation if priority differs from severity. | Suggested |
| Policy mapping | Applicable versioned ASVS requirement or internal control reference. Cite only supported mappings. | Suggested |
| Disagreement | Conflicting interpretations, unresolved question and effect on the rating or status. | Current |

**Keep four judgments separate.** Severity describes potential harm. Confidence describes the evidence. Priority determines scheduling. Verification records what was actually checked. A serious potential impact can have low confidence and no runtime confirmation.

## 7. Misuse and impact in plain language

| Include | What the reader needs | Label |
|---|---|---|
| Actor and prerequisites | Who could be affected or misuse the behavior, and what access or conditions are necessary. | Current |
| Misuse scenario | A brief narrative of the unintended outcome, understandable without technical details. | Current |
| Affected assets | Whose information, accounts, transactions, service availability or workflow is at risk. | Current |
| Potential versus observed harm | Distinguish plausible impact, demonstrated behavior and any verified incident. | Current |
| Technical impact | Confidentiality, integrity and availability implications, considered separately. | Suggested |
| Scope of impact | Single user, shared resource, tenant or wider service. Quantify only from evidence. | Suggested |
| Business impact | Customer harm, operational interruption, financial impact, privacy exposure or recovery effort. | Suggested |
| Limiting factors | Permission boundaries, deployment restrictions, compensating controls and residual risk. | Suggested |
| Related findings | Link related IDs and explain shared causes or dependencies without double-counting. | Suggested |

## 8. Reproduction and verification

| Include | What the reader needs | Label |
|---|---|---|
| Verification objective | The specific claim being checked and the behavior that would support or contradict it. | Suggested |
| Prerequisites | Isolated environment, build, role, synthetic fixture and relevant settings. | Conditional |
| Numbered steps | Repeatable, non-destructive checks or a regression test appropriate to the issue. | Conditional |
| Baseline | Behavior expected from ordinary use before the change. | Conditional |
| Expected before correction | The symptom supported by the evidence and any uncertainty. | Current |
| Expected after correction | Concrete acceptance criterion for the intended behavior. | Current |
| Actual result | What was observed and by whom, or “Not run — static review only.” | Current |
| Burp Suite Repeater example | When HTTP is relevant, include an evidenced method and route with synthetic values, an example host, required content headers and a benign body if needed. | Conditional |
| Response interpretation | Expected status, relevant body fields, headers, state changes or lack of side effects. Do not rely on a status code alone. | Conditional |
| Non-HTTP alternative | Local unit test, configuration comparison or other suitable check when HTTP cannot demonstrate the issue. | Conditional |
| Test evidence | Redacted request/response excerpts, test name, run ID, timestamp, screenshot or approved artifact link. | Suggested |
| Controls and limitations | Normal behavior that must continue working, conditions not tested and reproducibility limits. | Suggested |
| Cleanup | Test data or temporary configuration to restore, where relevant. | Suggested |

A proposed request or test is not an observed result. The reporting skill documents supplied evidence and does not execute requests.

## 9. Remediation and corrected code

| Include | What the reader needs | Label |
|---|---|---|
| Recommended fix | Specific change, where it belongs and which cause it addresses. | Current |
| Remediated code | Language-appropriate replacement excerpt or corrected configuration. State whether it is proposed or verified current code. | Current |
| Why it works | Connect the correction to the original defect and state any remaining dependencies. | Current |
| Implementation steps | Ordered changes across affected locations, configuration and regression checks. | Current |
| Before-and-after diff | Small reviewable patch or side-by-side comparison where it improves clarity. | Suggested |
| Immediate mitigation | Temporary containment, its limitations and the condition for removing it. | Suggested |
| Alternative fixes | Relevant options, trade-offs and rationale for the preferred approach. | Suggested |
| Compatibility | Effects on existing users, interfaces, stored data and integrations. | Suggested |
| Deployment plan | Dependencies, configuration changes, migration and rollout order, monitoring and rollback conditions. | Suggested |
| Verification plan | Which regression checks must pass, expected safe behavior and normal functionality to preserve. | Current |
| Residual risk | What remains after the proposed correction and what additional work is needed. | Conditional |
| Prevention | Reusable control, coding guidance or recurring regression check that would prevent recurrence. | Suggested |

## 10. Ownership, remediation tracking and acceptance

These are optional project-management fields. Include them when a team or tracking system supplies the information.

- Accountable engineering team, technical owner, security reviewer and business owner.
- Tracking ticket, related work items, fix pull request, commit and release.
- Opened date, triage date, assigned priority, target fix date and applicable remediation policy.
- Work status, next action, dependency, blocker and last updated date.
- Temporary mitigation owner, effective date, expiry and review date.
- If risk has been accepted, record the decision maker, documented rationale, scope, compensating controls and expiration date. Keep acceptance separate from a verified fix.
- Acceptance criteria, required evidence, verification owner and planned retest date.

## 11. Retest, disposition and closure

| Include | What the reader needs | Label |
|---|---|---|
| Original issue | Original report, finding ID, title, severity, location and historical impact. | Conditional |
| Current evidence | Updated location, changes observed, actual corrected code where available and comparison with the original. | Conditional |
| Retest verdict | Fixed, Partially Fixed, Not Fixed, Regression Detected or Unable to Verify. Explain the evidence for that verdict. | Conditional |
| Remaining work | Residual exposure, incomplete locations, missing evidence and next recommended action. | Conditional |
| Retest limits | Method, coverage, places where the original evidence was unavailable and whether runtime validation occurred. | Conditional |
| Review history | Contributor, reviewer, report revision, scope reviewed, decision and unresolved disagreements. | Record |
| Fix verification | Fixed build or commit, deployment evidence, test results and dates. Separate a source fix from a deployed fix. | Suggested |
| Disposition | Remediated, risk accepted, deferred, duplicate or rejected. Preserve rejected and duplicate decisions in the review record rather than inflating published totals. | Suggested |
| Closure | Closure date, approver, supporting artifacts, monitoring period and conditions for reopening. | Suggested |

## 12. Additions by finding type

The first three rows reflect existing specialized report rules. The remaining rows are optional context for an already documented finding.

| Finding type | Extra details worth including |
|---|---|
| SQL | Subtype, query or mapper, database operation, documented data-flow diagram, affected layer, code correction and limitations. |
| Secrets | Production/configuration versus test/fixture, credential kind, storage location, fully redacted excerpt, uncertainty about validity, safe replacement, rotation or revocation guidance and removal verification. |
| Retest | Original and current evidence, verdict justification, residual risk, methodology and follow-up. |
| Java / Spring | Module, package, class, method, participating framework components and applicable configuration. |
| JavaScript / TypeScript | Package, source file and symbol, browser or server context, route or component and relevant framework behavior. |
| Authentication and session | Identity boundary, session state, expected lifecycle, actual behavior, affected role and relevant provider assumptions. |
| Access control | Actor, action, object, ownership or tenant boundary, expected permission and observed decision. |
| Browser and API | Relevant origin, route, method, affected field, expected contract, browser or gateway assumptions and sanitized evidence. |
| Files and storage | File type, storage boundary, intended ownership, access policy, retention and affected processing stage. |
| Business logic or concurrency | Business invariant, allowed state transitions, expected transaction outcome, observed inconsistency and safeguards. |
| Dependencies | Package, resolved version, direct or transitive dependency, advisory ID and source, affected-version evidence, supported upgrade and uncertainty about actual use. |
| Configuration | Setting location, observed and expected values, precedence, deployment scope and evidence of effective configuration. |
| Privacy or logging | Data class, destination, intended audience, retention, masking policy and scope of possible disclosure. |
| Availability | Affected resource, expected limits, supplied measurements, uncertainty and operational consequences. |

## 13. Information to show once per report

Keep shared context above the findings or in linked records so each issue stays readable.

| Location | Contents |
|---|---|
| Report opening | Project, assessment type, target, source version when known, report revision, UTC generation time, scope, completion status and limitations. |
| Executive summary | What was found, who might be affected, most consequential risks, remediation priorities and outstanding work. |
| Totals | Critical, High, Medium, Low, Informational and Unrated. Count Confirmed, Potential and Insufficient Evidence separately. Retests show original severity and current verdict totals separately. |
| Issue index | Linked ID, name, severity, status or verdict, affected location and recommended action. |
| Coverage | Reviewed, Partial, Needs external evidence, Not reviewed, Not applicable, in-scope, excluded and undetermined counts. Link to the run's `coverage.md` for all 42 IDs, including grouped exclusions on focused reports. |
| Review history | Link to `scan-progress.md` for contributor responses, evidence decisions, aliases, review mode, [publication checks](../.github/skills/sast-report/publication.md) and pending work. |
| SQL exports | `summary.md` and `findings.json` use the same IDs, scope, counts and conclusions as the main report. |
| Optional administration | Report owner, intended audience, sensitivity marking, distribution, retention policy, glossary, references and change log. |

## Final editorial check

1. Can a reader identify the problem, affected component and priority from the index alone?
2. Can a developer locate every affected instance and distinguish observed code from a proposed correction?
3. Can a reviewer tell what was proven, what was assumed and what remains untested?
4. Can the team tell when the issue is fixed, who will verify it and what evidence would close it?
5. Do issue, severity, coverage and verdict counts reconcile without duplicate observations?
6. Are all credentials, personal data and unnecessary sensitive details removed from the report and supporting records?
