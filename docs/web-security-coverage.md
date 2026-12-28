# Web application security coverage

Use this catalog to classify supplied findings and describe the limits of a review. **Seven areas group 42 reporting families.** The 24 additional categories (`T01`–`T24`) describe more specific concerns. A category may relate to several families. The [reporting catalog](../.github/skills/sast-report/catalog.md) is the compact lookup used by the reporting skill.

Choose the primary family by the cause of the issue. Its area owns the finding for summary counts. Link other supported families and categories without increasing the finding count. For example, a document shared with another tenant because of an ownership error belongs to family 14 in area A. Family 28 describes the download context. Category T16 describes file sharing. This gives one finding and one retest verdict.

Each area lists its primary families first, then its additional categories. The final column describes evidence that can change the conclusion. A source observation may establish a defect while leaving public exposure, reachability or impact uncertain.

## A · Identity and access

| ID | Family | Examples | Additional context |
|---|---|---|---|
| 10 | Authentication | Account enumeration, weak identity proofing, insecure password policies, inconsistent sign-in controls, shared accounts, missing reauthentication, passwordless sign-in errors, weak abuse controls | Identity provider and gateway policy |
| 11 | Recovery and MFA | Unsafe reset processes, weak recovery codes, MFA enrollment gaps, insecure factor replacement, missing step-up authentication, device trust errors, passkey recovery gaps | Identity lifecycle and support processes |
| 12 | Session management | Session fixation, excessive idle or absolute lifetime, stale permissions, incomplete logout, ineffective revocation, unsafe cookie scope, missing cookie protections, concurrent session policy gaps, weak session identifiers | Session store and browser behavior |
| 13 | Federation and tokens | OAuth grant and consent errors, OIDC identity confusion, SAML trust failures, JWT issuer or audience mismatch, token lifetime errors, replay, overly broad scopes, refresh-token lifecycle gaps, incorrect token lifetime | Provider metadata, client registration and trust policy |
| 14 | Object and tenant authorization | IDOR, broken object-level authorization (BOLA), cross-tenant access, missing ownership checks, inconsistent parent and child permissions, unauthorized bulk operations, public sharing errors | Ownership model and tenant boundaries |
| 15 | Function authorization | Broken function-level authorization, missing role checks, excessive administrator privileges, unsafe impersonation, excessive service-account rights, missing separation of duties, missing checks on delegated actions | Permissions matrix and gateway policy |
| 16 | Property authorization | Mass assignment, overposting, unauthorized property updates, excessive response fields, restricted metadata exposure, inconsistent field masking | Field visibility and mutability by role |

| ID | Category | Related families | Examples | Additional context |
|---|---|---|---|---|
| T01 | Account lifecycle security | 10, 11, 15 | Unverified registration, invitation ownership errors, stale invitations, duplicate identities, incomplete offboarding, access after suspension, orphaned organization memberships | Provisioning and deprovisioning records |
| T02 | Account linking and identity changes | 10, 11, 13 | Unverified linking, identity collisions across providers, unsafe account merges, stale aliases, unsafe email changes, account unlinking that bypasses recovery policy | Identity ownership and account merge rules |
| T03 | Delegation and privileged support | 14, 15, 39 | Confused deputy behavior, lost actor identity, expired delegation still honored, excessive support access, approval conflicts, unaccountable emergency access | Effective user, acting user, approval and audit trail |

Related guidance includes [OWASP ASVS 5.0.0](https://asvs.owasp.org/), [OWASP API Security Top 10](https://api-security.owasp.org/editions/2023/en/0x11-t10/).

## B · Input and execution boundaries

| ID | Family | Examples | Additional context |
|---|---|---|---|
| 01 | Injection | OS command injection, argument injection, code injection, expression language injection, server-side template injection (SSTI), script injection, mail header injection | Interpreter or service configuration |
| 02 | SQL injection | SQL injection, native query injection, ORM query language injection, unsafe dynamic identifiers, stored procedure injection, second-order SQL injection, dynamic clauses | Database routines, privileges and driver configuration |
| 03 | Other query injection | NoSQL injection, LDAP injection, XPath or XQuery injection, graph query injection, search DSL injection, unsafe directory filters | Query engine and access policy |
| 24 | Input interpretation | HTTP parameter pollution, duplicate keys, ambiguous encoding, Unicode normalization errors, type confusion, truncation, integer overflow or underflow, signedness errors, locale-sensitive interpretation | Parser behavior and valid domain ranges |
| 25 | Structured data parsing | XML external entities (XXE), unsafe entity expansion, insecure XML transformations, unsafe YAML handling, schema validation gaps, ambiguous multipart parsing, mismatched content types | Parser versions and configuration |
| 26 | Object reconstruction | Unsafe deserialization, unsafe polymorphic binding, prototype pollution, untrusted object merging, object property clobbering, unintended type construction | Serialization libraries and trust boundaries |
| 41 | Memory and native boundaries | Out-of-bounds access, use after free, double free, uninitialized memory disclosure, unsafe pointer lifetime, native binding errors, unsafe size calculations | Native dependencies, runtime and build settings |

| ID | Category | Related families | Examples | Additional context |
|---|---|---|---|---|
| T04 | User-defined rules and expressions | 01, 15, 37 | Overprivileged formula evaluation, unsafe business rule expressions, unrestricted template capabilities, extension commands exceeding user authority | Intended rule language and permitted capabilities |
| T05 | API and data contract evolution | 19, 24, 26 | Unsafe defaults for missing fields, unknown-field acceptance, incompatible schema revisions, inconsistent treatment of null values, lost constraints during format conversion | Versioned contracts and compatibility promises |
| T06 | Plugin and sandbox isolation | 01, 37, 38, 41 | Untrusted plugin privileges, unsafe dynamic loading, missing process isolation, excessive host capabilities, shared state between untrusted extensions | Extension trust model and process boundaries |

Related guidance includes [MITRE CWE hierarchy](https://cwe.mitre.org/data/definitions/1000.html), [OWASP Top 10 2025](https://top10.owasp.org/2025/).

## C · Browser and HTTP security

| ID | Family | Examples | Additional context |
|---|---|---|---|
| 05 | Cross-site request forgery (CSRF) | Cross-site request forgery, login CSRF, unintended account linking, unsafe state changes, incomplete protection across request formats | Authentication mode and browser cookie behavior |
| 06 | Cross-site scripting (XSS) | Reflected XSS, stored XSS, DOM-based XSS, mutation XSS, unsafe rich text, unsafe Markdown rendering, HTML injection, unsafe SVG rendering, DOM clobbering | Rendering context and browser policies |
| 07 | Browser origin boundaries | Excessive CORS trust, unsafe cross-window messaging, clickjacking, cross-origin information leaks, insufficient frame isolation, unsafe popup relationships, weak browser isolation policy | Deployed headers and origin relationships |
| 08 | Browser state and caching | Sensitive browser storage, IndexedDB leakage, shared-device residue, private content cached offline, stale service workers, sensitive history or autofill exposure | Browser lifecycle and cache behavior |
| 09 | URL and navigation handling | Open redirects, untrusted navigation targets, unintended referrer disclosure, unsafe deep links, misleading URL interpretation, sensitive URL parameters | Client routing and redirect policy |
| 30 | HTTP boundaries | HTTP request desynchronization or smuggling, response splitting, header injection, host header trust, incorrect forwarded-header trust, proxy routing disagreements, ambiguous method handling | Every HTTP intermediary and protocol version |
| 31 | Shared caches | Web cache poisoning, cache deception, missing tenant isolation, private responses cached publicly, stale authorization decisions, incomplete cache invalidation | CDN policy, cache keys and actual headers |

| ID | Category | Related families | Examples | Additional context |
|---|---|---|---|---|
| T07 | Third-party browser content | 06, 07, 32, 38 | Excessive widget permissions, untrusted tag management, inadequate external resource integrity, sensitive information shared with analytics, inadequate iframe restrictions | Script ownership, integrity and data-sharing policy |
| T08 | Hybrid applications and embedded browsers | 07, 08, 09 | Overprivileged web-to-native bridges, incorrect origin trust, embedded browser session leakage, unverified application links, unsafe local resource access | Host application and WebView policy |
| T09 | Domain and origin lifecycle | 07, 30, 35, 37 | Dangling service bindings, obsolete trusted origins, unverified custom domains, stale domain ownership, incorrect virtual-host isolation | Domain ownership and deployment inventory |

Related guidance includes [OWASP ASVS](https://asvs.owasp.org/), [MITRE CWE hierarchy](https://cwe.mitre.org/data/definitions/1000.html).

## D · APIs, integrations and messaging

| ID | Family | Examples | Additional context |
|---|---|---|---|
| 04 | Server-side request forgery (SSRF) | Server-side request forgery (SSRF), untrusted outbound destinations, unintended internal service access, insecure callback destinations, redirect policy gaps | Network routes and outbound policy |
| 19 | API lifecycle | Undocumented APIs, obsolete versions, inconsistent policy across interfaces, shadow services, exposed internal interfaces, incomplete deprecation, missing API ownership | Deployed API inventory |
| 20 | GraphQL and RPC | GraphQL resolver authorization gaps, restricted field disclosure, uncontrolled query complexity, excessive batching, gRPC method policy gaps, unintended reflection or schema exposure | Schema, execution limits and gateway settings |
| 21 | WebSockets and streaming | Cross-site WebSocket hijacking, unauthorized subscriptions, cross-channel disclosure, stale permissions on persistent connections, unsafe event-stream resumption, server-sent event leakage | Origin policy and session lifetime |
| 22 | Integrations and webhooks | Unverified webhooks, callback ownership errors, unsafe trust in partner responses, stale event acceptance, overprivileged integrations, unsafe partner data propagation | Partner contracts and delivery guarantees |
| 23 | Queues and background jobs | Lost caller identity in background jobs, cross-tenant queues, stale permissions, untrusted message provenance, duplicate delivery, sensitive dead-letter records, unsafe job cancellation | Broker permissions, event provenance and retries |

| ID | Category | Related families | Examples | Additional context |
|---|---|---|---|---|
| T10 | Gateway and service identity | 13, 15, 19, 30 | Identity lost between gateway and service, excessive downstream scopes, inconsistent enforcement across routes, unauthenticated internal service calls, misplaced trust in client-supplied identity | Gateway policy and service identities |
| T11 | Event ordering and replay | 18, 21, 23 | Stale events overriding newer state, repeated side effects, inconsistent replay authorization, lost revocation events, messages delivered to previous owners | Delivery guarantees and expected ordering |
| T12 | Email, SMS and notification security | 09, 22, 32, 36 | Wrong-recipient delivery, sensitive notification previews, stale device registrations, unintended forwarding, disclosure through shared recipients, unauthorized message sending | Recipient consent, message content and provider policy |

Related guidance includes [OWASP API Security Top 10](https://api-security.owasp.org/editions/2023/en/0x11-t10/).

## E · Business rules and resilience

| ID | Family | Examples | Additional context |
|---|---|---|---|
| 17 | Business rules | Unauthorized workflow transitions, missing approvals, skipped prerequisites, repeated benefits, inconsistent pricing, improper entitlement changes, missing transaction confirmation | Product rules and accounting invariants |
| 18 | Concurrent operations | Race conditions, time-of-check/time-of-use errors, lost updates, stale decisions, missing idempotency, double processing, inconsistent locking, shared request state | Transaction isolation and retry semantics |
| 36 | Resource consumption | Denial of service, regular expression complexity, unbounded recursion or iteration, unrestricted pagination, missing quotas, unbounded memory or disk use, worker starvation, cost amplification | Capacity, timeouts, service limits and traffic patterns |
| 40 | Exceptional conditions | Fail-open behavior, incomplete rollback, partial writes, unsafe retries, error detail leakage, inconsistent fallback policy, silent failures, unreleased resources | Failure behavior and downstream guarantees |

| ID | Category | Related families | Examples | Additional context |
|---|---|---|---|---|
| T13 | Automated business functionality abuse | 10, 17, 36 | Bulk account abuse, credential stuffing exposure, inventory hoarding, scalping, automated scraping, fake engagement, spam, promotion abuse, notification flooding | Permitted use, business impact and observed traffic |
| T14 | Payments, credits and subscriptions | 17, 18, 22, 40 | Incorrect amount or currency, rounding errors, duplicate settlement, over-refunds, payment status divergence, stale subscription rights, inconsistent ledger balances, unverified reconciliation | Accounting invariants and provider settlement records |
| T15 | Business continuity and disaster recovery | 32, 36, 40 | Missing restoration evidence, insecure backups, loss of security state during failover, recovery that restores revoked access, excessive retry cascades, loss of deletion records | Restore exercises, recovery objectives and failover policy |

Related guidance includes [OWASP Automated Threats](https://owasp.org/www-project-automated-threats-to-web-applications/), [OWASP Top 10 2025](https://top10.owasp.org/2025/).

## F · Files, privacy and data protection

| ID | Family | Examples | Additional context |
|---|---|---|---|
| 27 | File and path access | Path traversal, local or remote file inclusion, archive path traversal, unsafe symbolic links, insecure temporary files, unintended overwrite, directory listing exposure | Filesystem permissions and storage isolation |
| 28 | Uploads and downloads | Unsafe file uploads, active content exposure, file type confusion, public object access, unauthorized downloads, excessive signed-link lifetime, unsafe content disposition | Storage permissions, hosting origin and response headers |
| 29 | Document and export safety | CSV or spreadsheet formula injection, untrusted document content, unsafe PDF generation, insecure file conversion, embedded metadata disclosure, unintended data in reports | Consumer software and processing isolation |
| 32 | Sensitive data and privacy | Excessive collection, confidential response data, sensitive logs or telemetry, URL leakage, unprotected exports, production data in test systems, incomplete masking, indirect identification, excessive retention | Data classification and retention rules |
| 33 | Credentials and secrets | Hardcoded credentials, exposed signing material, secrets in client bundles, sensitive fixture data, plaintext configuration secrets, insecure secret distribution, inadequate revocation, exposed production secrets in test fixtures | Credential provenance and lifecycle, without using live values |
| 34 | Cryptographic controls | Inadequate password storage, insufficient protection at rest, missing integrity controls, unsafe key storage, inadequate randomness for security decisions, inconsistent cryptographic policy | Approved cryptographic policy and key management |
| 35 | Transport security | Cleartext communication, mixed content, missing peer verification, unsafe TLS termination, unprotected service connections, incorrect certificate identity checks | Deployed certificates, load balancers and service connections |

| ID | Category | Related families | Examples | Additional context |
|---|---|---|---|---|
| T16 | File sharing and collaboration | 14, 27, 28, 32 | Share links that outlive revocation, excessive inherited access, public previews of private files, stale access to prior versions, ownership-transfer errors | Sharing model, link policy and version permissions |
| T17 | Data lifecycle and consent | 17, 32, 39 | Missing consent records, processing after withdrawal, purpose drift, excessive retention, incomplete erasure, unauthorized data portability, inappropriate secondary use, incomplete third-party deletion | Applicable policy, consent history and retention schedule |
| T18 | Database and storage authorization | 14, 15, 16, 32, 37 | Excessive database permissions, weak row or column isolation, cross-tenant search indexes, shared storage namespace errors, unauthorized replica access, exposed snapshots, stale access through materialized views | Effective database grants, tenant policies and backup access |
| T19 | Key and certificate lifecycle | 33, 34, 35 | Unmanaged key ownership, missing expiration alerts, inadequate rotation, stale trust stores, ineffective revocation, shared keys across environments | Key inventory, certificate policy and renewal records |

Related guidance includes [OWASP Privacy Risks](https://owasp.org/www-project-top-10-privacy-risks/), [OWASP ASVS](https://asvs.owasp.org/).

## G · Platform, delivery and AI

| ID | Family | Examples | Additional context |
|---|---|---|---|
| 37 | Configuration and deployment | Exposed debug or administrative features, insecure defaults, excessive application privileges, unsafe feature flags, missing security headers, permissive storage settings, environment drift | Effective production settings and deployment manifests |
| 38 | Dependency and build integrity | Affected dependency versions, unsupported components, missing dependency inventory, untrusted package sources, insecure updates, missing artifact integrity, unverified build provenance, untrusted third-party scripts | Resolved versions, advisories, build provenance and runtime use |
| 39 | Logging and alerting | Missing security events, log injection, sensitive log fields, inaccurate actor attribution, insufficient alerting, unprotected audit records, inadequate retention, incomplete correlation | Event collection, access controls and alert delivery |
| 42 | AI-enabled web features | Prompt injection, sensitive model output, untrusted generated content, retrieval leakage, missing vector-store isolation, data or model poisoning, model supply chain risks, unsafe reliance on incorrect output, unbounded inference cost, untrusted instructions influencing model behavior | Tool permissions, data isolation and model behavior |

| ID | Category | Related families | Examples | Additional context |
|---|---|---|---|---|
| T20 | Secure architecture and trust assumptions | 14, 15, 17, 37, 40 | Unclear security boundaries, missing separation of duties, privileged operations without independent approval, unsafe trust in external components, insecure default access, mismatched security assumptions across services | Design decisions, data-flow diagrams and intended trust relationships |
| T21 | Cloud and workload isolation | 15, 35, 37 | Overprivileged workload identities, excessive container permissions, inadequate network segmentation, exposed control planes, weak namespace isolation, unsafe serverless permissions, infrastructure policy drift | Cloud IAM, workload manifests and actual enforcement |
| T22 | CI/CD and release permissions | 15, 33, 38, 39 | Excessive pipeline privileges, missing release approvals, untrusted build inputs, inadequate runner isolation, exposed build credentials, insufficient artifact traceability | Pipeline permissions, approval records and build environment |
| T23 | Incident response readiness | 32, 39, 40 | Unowned alerts, missing escalation paths, inadequate incident evidence, incomplete revocation procedures, missing breach response records, weak containment accountability | Runbooks, ownership, response exercises and observed outcomes |
| T24 | AI agent permissions and oversight | 15, 22, 39, 42 | Excessive tool authority, unapproved consequential actions, identity confusion during delegation, untrusted tool responses, cross-user memory leakage, missing human oversight, weak action auditability, cascading agent errors | Tool permissions, approval policy, memory boundaries and action history |

Related guidance includes [OWASP Kubernetes](https://owasp.org/www-project-kubernetes-top-ten/), [OWASP CI/CD](https://owasp.org/www-project-top-10-ci-cd-security-risks/), [OWASP LLM risks](https://genai.owasp.org/llm-top-10/), [OWASP Agentic Applications 2026](https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications-for-2026/).

## Reporting scope

Use the [coverage reference](../.github/skills/sast-report/coverage.md) for family IDs, states, exclusions and unresolved scope. The [review protocol](../.github/skills/sast-report/review.md) defines how to record evidence and decisions. Missing deployment information can limit a conclusion even when a source observation is clear. A report with zero confirmed issues can still have incomplete coverage.

The groupings are project-specific. [OWASP Top 10 2025](https://top10.owasp.org/2025/) and the [API Security Top 10](https://api-security.owasp.org/editions/2023/en/0x11-t10/) provide additional risk classifications. No list guarantees complete coverage.
