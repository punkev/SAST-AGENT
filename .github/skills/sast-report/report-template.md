# Markdown report template

Use saved evidence. Omit empty blocks. State shared limits once. Escape table separators, links and fences. Use relative links.

## Report opening

```markdown
# {Project} — {assessment type} report

## Executive summary

{Scope, confirmed impact, affected users and first action.}

| Run | Status | Generated (UTC) | Scope and coverage | Limitations |
|---|---|---|---|---|
| {run name and report revision} | {Complete or Partial} | {ISO timestamp or Unknown} | {profile, target, revision, selection, baseline if relevant, reviewed vs planned} | {skipped, pending or unavailable evidence} |

| Status | Critical | High | Medium | Low | Informational | Unrated | Total |
|---|---:|---:|---:|---:|---:|---:|---:|
| Confirmed | {n} | {n} | {n} | {n} | {n} | {n} | {n} |
| Potential | {n} | {n} | {n} | {n} | {n} | {n} | {n} |
| Insufficient Evidence | {n} | {n} | {n} | {n} | {n} | {n} | {n} |
| Total | {n} | {n} | {n} | {n} | {n} | {n} | {n} |

{Separate unresolved entries. Potential requires manual verification. Add relevant breakdowns.}

**Method and retest status** — {Actual roles and contributions, verifier and independent IDs or Owner only, runtime limits and retest reference if supplied.}

### Coverage and review

| Reviewed | Partial | Needs external evidence | Not reviewed | Not applicable | In scope | Excluded | Undetermined |
|---:|---:|---:|---:|---:|---:|---:|---:|
| {n} | {n} | {n} | {n} | {n} | {n} | {n} | {n} |

[Coverage by family](coverage.md) · [Review history](scan-progress.md)

**Outstanding work** — {Unresolved family IDs, missing contributors and the effect on completion, or no remaining scope gaps.}

**Evidence review** — {Completed assignments / required, missing responses, affected IDs and limitations. Link to the checkpoint.}

**Report review** — {Mode, revision, actual contributors and reviewer, scope of review and unresolved disagreements.}

### Issue index

| ID | Issue | Severity | Status | Affected location | Recommended action |
|---|---|---|---|---|---|
| [{ID}](#{lowercase-id}) | {short title} | {rating} | {status} | {component and file:line} | {specific next action} |

## Findings
```

- Count each ID once. Fill all severity cells. Preserve custom labels in details, using Unrated without a supplied mapping.
- With zero IDs omit index and details. Say “No issues identified in the reviewed scope” only for completed work. Otherwise say “No issues recorded so far” and list gaps.
- Sort each group by severity. Use stable ID-only headings (`FINDING-001` onward). Qualify overlapping paths by root. Link verified, encoded paths and lines only.
- Full and mixed reports group code, production/configuration secrets and test/fixture secrets. Secrets-only uses the last two. Summarize reviewed empty, excluded and unavailable groups separately.

## Repeat for each issue

````markdown
### {ID}

**{Issue name}**

| Severity | Status | Classification | Affected component |
|---|---|---|---|
| {rating} | {status} | {supported CWE, OWASP category with edition, supplied CVSS version, score and vector} | {service, route, worker or configuration} |

**Original references** — {Source IDs and aliases, linked evidence when available.}

**Why this severity** — {Impact, prerequisites and basis for any rating change.}

**Review area and family** — {Primary area and family ID with names, or Unmapped. Include related family IDs and applicable category IDs and names.}

**Evidence and confidence** — {Contributor, verification mode, confidence, rationale and unresolved disputes.}

#### Description

{Expected behavior, observed deviation or open question and supported root cause.}

#### Where and how it was found

- {Linked file and line range, class or function, and its role. Repeat for every affected location.}
- {Review method, concrete observation, relevant control and why it was insufficient or remains uncertain.}
- {For data flow, trace the evidenced entry point through intermediate code to the affected operation. Cite each hop.}

#### Impact

{Plain-language prerequisites, scenario, technical and business impact. Distinguish possible and observed harm.}

#### Source evidence

{Reference the affected lines above. Explain any redactions.}

```{language}
{Minimal verbatim excerpt, with sensitive values removed}
```

#### Correction

{Proposed fix or Verified current code, with provenance.}

```{language}
{Framework-specific correction or observed fixed code}
```

**Rationale** — {How the correction addresses the cause.}

#### Remediation steps

1. {Specific change and location.}
2. {Follow-up configuration, rollout or regression check appropriate to this issue.}

#### Reproduction and verification

**Prerequisites** — {Test fixture, environment and relevant permissions.}

1. {Describe a safe, repeatable check using synthetic data or the relevant unit test.}
2. {State what to inspect and how to verify the corrected behavior.}

**Burp Suite Repeater example** — {Purpose of the benign HTTP check, if applicable.}

```http
{evidenced method and route with harmless example values} HTTP/1.1
Host: example.invalid

```

| Check | Result |
|---|---|
| Expected before correction | {Symptom supported by the evidence, with uncertainties} |
| Expected after correction | {Concrete acceptance criterion} |
| Observed | {Supplied result and evidence, or Not run — static review only} |

[Back to issue index](#issue-index)
````

- For Potential and Insufficient Evidence, lead with the question and missing evidence. Omit speculative fixes and reproduction steps. Never invent code, locations, ratings or results.
- For confirmed issues without code, describe the fix in prose. Show relevant settings. Label untested proposals.
- Use only evidenced benign HTTP examples with synthetic values. Never send requests or include credentials, exploit or bypass payloads. Otherwise describe a local check.

## Adaptations

- **SQL** — `FINDING-SQL-001` onward. Give subtype, operation, query or mapper. Diagram documented relationships only. Summarize subtypes, module and endpoint coverage and gaps.
- **Secrets** — `SEC-PROD-001` and `SEC-TEST-001` onward. Give type, storage, exposure limits, redacted evidence and replacement where known. Address removal and rotation or revocation without assuming validity.
- **Retest** — Use the [dedicated retest report template](retest-report-template.md) in place of this layout.
