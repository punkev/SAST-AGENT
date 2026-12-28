# Coverage reference

Use supplied evidence only. Write `RUN_DIR/coverage.md`, never this file. Start with run, revision, profile, selection, exclusions and actual contributors.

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

Full web, Java and JS consider 01–42 within requested modules. SQL-only covers 02, secrets-only 33. Respect narrower selections. Role names never establish coverage.

Justify applicability, work and gaps per planned module before aggregation. Unsupported modules leave gaps. Distinguish inline work from supplied specialist results, especially 02. For 38 disclose excluded lockfiles and distinguish declared versions from supplied resolution evidence.

| ID | Family | Scope | Coverage state | Contributor and evidence | Issue IDs | Gap or reason |
|---|---|---|---|---|---|---|

Group the family table by the seven [catalog areas](catalog.md) A–G, in numeric order within each area. List each in-scope family once with links to retained issues. Show applicable `T01`–`T24` labels beside those links only. Keep area headings and tags out of all family counts. Counts, exclusions or disputes alone cannot prove coverage. Timeouts and truncation leave gaps unless covered elsewhere.

Use the first matching state.

1. **Not applicable** — Feature demonstrably absent throughout scope.
2. **Not reviewed** — No assessment evidence.
3. **Partial** — Some source work or comparisons are missing. Identify them.
4. **Needs external evidence** — Source work complete, required external fact missing.
5. **Reviewed** — All required work evidenced. Justify any zero.

**Out** (excluded) and **Undetermined** (uncertain scope) require reasons and no state. Focused reports may group these by reason across areas and omit empty headings.

Retests use selected original families with fresh coverage. Flag unmatched requests. Without matches use **Not reviewed** for known requested families and **Undetermined** for uncertain ones. Only verified empty baselines without gaps or unresolved requests allow all 42 **Out**.

Expand ranges in the family rollup only. Each ID 01–42 occurs once there. Five state counts sum to in scope. In scope + excluded + undetermined = 42. List unresolved IDs. Any scope gap, missing required contribution, unmapped issue, uncertain scope or state 2–4 makes the assessment Partial.
