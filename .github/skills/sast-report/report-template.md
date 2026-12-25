# Markdown report template

Use saved evidence. Lead with the affected component, impact and first action. Omit unused blocks and empty headings. State shared limitations once. Escape supplied Markdown, including table separators, links and code fences. Resolve verified links relative to the output file.

## Report opening

```markdown
# {Project} — {assessment type} report

## Executive summary

{What was reviewed, what was found, who could be affected and what to fix first.}

| Run | Status | Generated (UTC) | Scope and coverage | Limitations |
|---|---|---|---|---|
| {run name and report revision} | {Complete or Partial} | {ISO timestamp or Unknown} | {target, source revision if known, components reviewed vs planned} | {skipped, pending or unavailable evidence} |

| Status | Critical | High | Medium | Low | Informational | Unrated | Total |
|---|---:|---:|---:|---:|---:|---:|---:|
| Confirmed | {n} | {n} | {n} | {n} | {n} | {n} | {n} |
| Needs review | {n} | {n} | {n} | {n} | {n} | {n} | {n} |
| Total | {n} | {n} | {n} | {n} | {n} | {n} | {n} |

{Type-specific breakdown, if applicable.}

### Coverage and review

| Reviewed | Partial | Needs external evidence | Not reviewed | Not applicable | In scope | Excluded | Undetermined |
|---:|---:|---:|---:|---:|---:|---:|---:|
| {n} | {n} | {n} | {n} | {n} | {n} | {n} | {n} |

[Coverage by family](coverage.md) · [Review history](scan-progress.md)

**Outstanding work** — {Unresolved family IDs, missing contributors and the effect on completion, or no remaining scope gaps.}

**Report review** — {Mode, revision, actual contributors and reviewer, scope of review and unresolved disagreements.}

### Issue index

| ID | Issue | Severity | Status | Affected location | Recommended action |
|---|---|---|---|---|---|
| [{ID}](#{lowercase-id}) | {short title} | {rating} | {status} | {component and file:line} | {specific next action} |

## Findings
```

- Fill every severity column and count each retained ID once. Keep custom labels in the details and use Unrated unless a mapping is supplied. Show unknown coverage separately from zero.
- For zero retained IDs omit the index, findings heading and details. Retain any required group summaries. Say “No issues identified in the reviewed scope” only for completed work. Otherwise say “No issues recorded so far” and list gaps.
- Sort the index by severity within groups. Use stable ID-only headings (`FINDING-001` onward). Qualify overlapping paths with distinct project roots in the index and details. Link only verified, encoded source paths and lines. Otherwise cite them as text.
- Full and mixed reports use three peer sections for code, production and configuration secrets, and test and fixture secrets. Secrets-only reports use the last two. Distinguish reviewed empty groups from excluded or unavailable groups.

## Repeat for each issue

````markdown
### {ID}

**{Issue name}**

| Severity | Status | Classification | Affected component |
|---|---|---|---|
| {rating} | {status} | {supported classifications and any supplied, substantiated score and vector} | {service, route, worker or configuration} |

**Why this severity** — {Impact, exposure and prerequisites that justify the rating.}

**Evidence and confidence** — {Family IDs, contributor, confidence level and basis. Include any disputed conclusion and the outstanding question.}

#### Description

{Expected behavior and observed deviation.}

#### Where and how it was found

- {Linked file and line range, class or function, and its role. Repeat for every affected location.}
- {Review method, concrete observation, relevant control and why it was insufficient or remains uncertain.}
- {For data flow, trace the evidenced entry point through intermediate code to the affected operation. Cite each hop.}

#### Impact

{In plain language, describe who needs what access, what they could cause, and whose data or work could be affected. Distinguish possible consequences from observed harm.}

#### Source evidence

{Reference the affected lines above. Explain any redactions.}

```{language}
{Minimal verbatim excerpt, with sensitive values removed}
```

#### Correction

{Label as Proposed fix or Verified current code, with provenance.}

```{language}
{Concrete correction for this language and framework or the observed fixed code}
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

- For Needs review, state the unresolved claim and evidence needed to decide it. Omit unsupported scores. If code is unavailable, cite the observation and describe the proposed change in prose. Never fabricate excerpts, line numbers or results.
- For configuration issues show the setting and correction. Label untested proposals.
- Include a benign request only for evidenced HTTP checks, with synthetic values. Never send requests or include credentials, exploit or bypass payloads. Otherwise omit the HTTP block and describe a local check.

## Adaptations

- **SQL** — `FINDING-SQL-001` onward. Include the primary subtype, query or mapper and operation. Show a Mermaid diagram only when the relationships are documented. Use plain labels and identify gaps. Summarize subtypes and known module and endpoint coverage.
- **Secrets** — `SEC-PROD-001` and `SEC-TEST-001` onward. Summarize both groups and exclusions. Describe type, storage and exposure uncertainty. Show a safe redacted excerpt and replacement if available. Address rotation or revocation and removal verification without using the credential or assuming validity.
- **Retest** — Use the [dedicated retest report template](retest-report-template.md) in place of this layout.
