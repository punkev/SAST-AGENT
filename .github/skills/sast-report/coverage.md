# Coverage reference

Use supplied evidence only. Write `RUN_DIR/coverage.md`, never this file. Start with run, revision, scope and contributors.

```text
01 Injection
02 SQL injection
03 Other query injection
04 Server-side request forgery (SSRF)
05 Cross-site request forgery (CSRF)
06 Cross-site scripting (XSS)
07 Browser origin boundaries
08 Browser state and caching
09 URL and navigation handling
10 Authentication
11 Recovery and MFA
12 Session management
13 Federation and tokens
14 Object and tenant authorization
15 Function authorization
16 Property authorization
17 Business rules
18 Concurrent operations
19 API lifecycle
20 GraphQL and RPC
21 WebSockets and streaming
22 Integrations and webhooks
23 Queues and background jobs
24 Input interpretation
25 Structured data parsing
26 Object reconstruction
27 File and path access
28 Uploads and downloads
29 Document and export safety
30 HTTP boundaries
31 Shared caches
32 Sensitive data and privacy
33 Credentials and secrets
34 Cryptographic controls
35 Transport security
36 Resource consumption
37 Configuration and deployment
38 Dependency and build integrity
39 Logging and alerting
40 Exceptional conditions
41 Memory and native boundaries
42 AI-enabled web features
```

## Accounting

Full web reviews cover all 42 families. Java and JS default to all 42 in their own modules unless narrowed. SQL-only covers 02 and secrets-only 33. Use the declared scope. Never infer it from findings. Flag unmapped items.

| ID | Family | Scope | Coverage state | Contributor and evidence | Issue IDs | Gap or reason |
|---|---|---|---|---|---|---|

List each in-scope ID once, in order. Link retained report IDs. Cite the inventory of reviewed and omitted components for this target and source snapshot. Neither a finding count nor excluded records establish coverage. A disputed claim alone does not determine coverage. Count a timed out or truncated module as unfinished unless other evidence covers it.

Choose one state per in-scope family, in this order.

1. **Not applicable** — Evidence establishes the feature is absent throughout the scope.
2. **Not reviewed** — No assessment evidence for the planned components.
3. **Partial** — Some required components or comparisons are missing. Identify them.
4. **Needs external evidence** — All planned source work is evidenced but a required external fact is missing.
5. **Reviewed** — All required work is evidenced. Record zero only when supported.

Use **Out** for exclusions and **Undetermined** for uncertain scope. Give a reason and no coverage state. Focused reports may group these IDs by scope and reason. Full reports retain 42 rows.

Retests cover the original families of selected issues. Flag unmatched requests. Never carry forward previous coverage. If no issues match, mark known requested families **Not reviewed** and uncertain ones **Undetermined**. Mark all 42 **Out** only for a verified empty baseline with no gaps or unresolved requests.

Check that each ID from 01 through 42 occurs exactly once after expanding ranges. The five counts sum to known in-scope families. In scope plus excluded plus undetermined equals 42. List unresolved IDs. Mark the assessment Partial for any coverage gap, missing required contribution, unmapped issue, undetermined scope or state of Partial, Needs external evidence or Not reviewed.
