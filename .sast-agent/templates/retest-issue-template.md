# Prepare a retest issue file

Copy only the Markdown inside the block into `reported-issues.md`. For a preliminary PDF, use the [extraction prompt](pdf-to-retest-prompts.md) instead. Attach the completed file and updated source to the retest agent. This file describes the **original report**. The agent supplies current evidence and verdicts separately.

````markdown
# Reported issues — {project}

- Source report: {title, filename, version and date as supplied}
- Original assessment: {date, target, environment and revision if known}
- Selection: {All, or exact requested references}
- Source total: {reported total or Unknown}
- Extracted: {number of distinct selected issue sections}
- Unresolved: {unmatched or ambiguous requests, unreadable pages, count discrepancies or None}

## Issue RI-001

- Original reference: {exact original ID or Not provided}
- Title: {original issue name}
- Source citation: {page, section or other evidence reference}
- Original severity: {exact original label or Unrated}
- Original status: {verbatim or Not provided}
- Prior verification: {intervening revision, verified outcome and citation if available, otherwise Not provided}
- Classification: {reported type, CWE and score if supplied}
- Affected component: {feature, module or service}
- Environment: {optional environment label or redacted host}

### Original observation

{Expected behavior, reported deviation, impact and prerequisites. Attribute claims to the source.}

### Affected locations

- L1 — {file and lines, symbol, component or other identifier} — {source citation}

### Original evidence

{Redacted code excerpt or summary of documented observations, verification method and limitations.}

### Remediation and acceptance

{Reported remediation, required outcome and any documented acceptance criteria.}

### Notes and gaps

{Missing or conflicting information, redactions, related IDs and optional developer notes with their source.}
````

## Rules for a reliable handoff

- Use one header per report and one `## Issue RI-NNN` section per original finding. Repeat only that section. Assign a unique, stable local key even when an original ID is absent or reused. Preserve keys when selecting a subset. Keep separate observations of the same finding as locations L1, L2 and so on.
- Give each issue a title or reference, the original concern and at least one way to identify the affected component when available. Keep identifiable issues even if incomplete. If no location is documented, write `Not provided` without a location number. Quote source text containing headings. Escape links and HTML as inert text or omit them. Do not count blank examples. A missing host, reproduction steps, CWE or exact line number alone does not prevent review.
- Record prior verification only when attributed to a specific revision. Preserve the original status and severity verbatim. Use `Unrated` if missing. Use `Not provided` or `Unreadable` for other gaps. Use `None` only for a known empty list. Record missing evidence and conflicting statements with their sources. Never supply assumed facts or a fabricated test.
- Include only safe evidence. Replace entire sensitive values with `[REDACTED]`, including in URLs, logs and code. Summarize any original runtime observations without copying live requests, payloads or personal data.
- Check that **Extracted** equals the number of real issue sections. Record discrepancies, missing pages and unmatched selections in **Unresolved**. Keep the source total separate. A partial import can still be reviewed.
- For an existing handoff, select issues by local key, original ID or unambiguous exact title. When sharing a subset, flag IDs or titles also used by omitted findings and include the relevant citations. Without a narrower request, all real issue sections are in scope.

