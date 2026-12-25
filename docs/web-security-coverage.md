# Web application security coverage

## Web and API issue families

Use this inventory to describe the scope and limits of a defensive review. The examples overlap. A single incident may involve several families, and one underlying defect should keep one finding ID. For example, SQL injection belongs to the injection family. A reference to a family in an agent file does not establish that a particular application was assessed for it.

The last column identifies **additional context** that can change the conclusion. Source evidence can establish a coding defect even when public exposure, reachability or impact remains uncertain.

| # | Family | Examples | Additional context |
|---|---|---|---|
| 01 | Injection | Command, expression language, server-side template, LDAP, XPath and mail header injection | Interpreter or service configuration |
| 02 | SQL injection | SQL, native and ORM query injection, dynamic identifiers, stored procedures and second-order injection | Database routines, privileges and driver configuration |
| 03 | Other query injection | NoSQL, search DSL, directory and graph query injection | Query engine and access policy |
| 04 | Server-side request forgery (SSRF) | Unrestricted server-side fetches, unsafe callback destinations or redirects | Network routes and outbound policy |
| 05 | Cross-site request forgery (CSRF) | Unprotected state changes, login CSRF and unintended cross-origin actions | Authentication mode and browser cookie behavior |
| 06 | Cross-site scripting (XSS) | Reflected, stored, DOM-based and mutation XSS, unsafe rich content | Rendering context and browser policies |
| 07 | Browser origin boundaries | Excessive CORS trust, unsafe cross-window messaging, clickjacking and frame isolation failures | Deployed headers and origin relationships |
| 08 | Browser state and caching | Sensitive local storage, shared-device residue and unsafe service worker caching | Browser lifecycle and cache behavior |
| 09 | URL and navigation handling | Open redirects, unsafe navigation schemes and unintended referrer disclosure | Client routing and redirect policy |
| 10 | Authentication | Account enumeration, inconsistent identity checks, weak password policy and missing abuse controls | Identity provider and gateway policy |
| 11 | Recovery and MFA | Weak reset, enrollment, account linking, factor replacement or step-up controls | Identity lifecycle and support processes |
| 12 | Session management | Fixation, weak session identifiers, incomplete logout, missing invalidation and unsafe cookie scope | Session store and browser behavior |
| 13 | Federation and tokens | OAuth, OIDC, SAML or JWT trust failures, incorrect audience, issuer, lifetime or replay handling | Provider metadata, client registration and trust policy |
| 14 | Object and tenant authorization | IDOR, broken object-level authorization (BOLA), cross-tenant reads or writes | Ownership model and tenant boundaries |
| 15 | Function authorization | Missing role, administrator, service-account or delegated-action restrictions | Permissions matrix and gateway policy |
| 16 | Property authorization | Mass assignment, overposting, excessive response data and restricted field changes | Field visibility and mutability by role |
| 17 | Business rules | Invalid workflow transitions, missing approvals, repeated benefits, inconsistent pricing and refund rules | Product rules and accounting invariants |
| 18 | Concurrent operations | Race conditions, stale decisions, duplicate transactions and missing idempotency | Transaction isolation and retry semantics |
| 19 | API lifecycle | Obsolete API versions, undocumented endpoints and inconsistent policy across interfaces | Deployed API inventory |
| 20 | GraphQL and RPC | Resolver authorization gaps, unintended field exposure, unconstrained request complexity and batch operations | Schema, execution limits and gateway settings |
| 21 | WebSockets and streaming | Cross-site WebSocket hijacking, subscription leakage and stale permissions on persistent connections | Origin policy and session lifetime |
| 22 | Integrations and webhooks | Untrusted third-party responses, unsigned events, replay and incorrect callback ownership | Partner contracts and delivery guarantees |
| 23 | Queues and background jobs | Lost caller identity, stale permissions, cross-tenant messages and duplicate processing | Broker permissions, event provenance and retries |
| 24 | Input interpretation | Ambiguous parameters, inconsistent canonicalization, type confusion, numeric overflow and truncation | Parser behavior and valid domain ranges |
| 25 | Structured data parsing | XML external entities (XXE), unsafe document expansion and insecure XML transformations | Parser versions and configuration |
| 26 | Object reconstruction | Unsafe deserialization, unsafe type binding, prototype pollution and untrusted object merging | Serialization libraries and trust boundaries |
| 27 | File and path access | Path traversal, file inclusion, archive traversal, unsafe symbolic links and temporary file exposure | Filesystem permissions and storage isolation |
| 28 | Uploads and downloads | Unsafe file types, active content, public objects, unauthorized downloads and excessive signed-link lifetime | Storage permissions, hosting origin and response headers |
| 29 | Document and export safety | Spreadsheet formula injection, untrusted document content and unsafe media conversion | Consumer software and processing isolation |
| 30 | HTTP boundaries | Request desynchronization, response splitting, host header trust and inconsistent proxy interpretation | Every HTTP intermediary and protocol version |
| 31 | Shared caches | Cache poisoning, cache deception, private data cached publicly and missing tenant separation | CDN policy, cache keys and actual headers |
| 32 | Sensitive data and privacy | Excessive collection, exposure in responses, URLs, logs, telemetry, backups and long-lived exports | Data classification and retention rules |
| 33 | Credentials and secrets | Embedded credentials, exposed signing material and production secrets in client bundles or fixtures | Credential provenance and lifecycle, without using live values |
| 34 | Cryptographic controls | Inadequate password storage, weak randomness, unsafe key handling and missing integrity protection | Approved cryptographic policy and key management |
| 35 | Transport security | Cleartext connections, missing peer verification, unsafe TLS termination and mixed content | Deployed certificates, load balancers and service connections |
| 36 | Resource consumption | Unbounded operations, excessive memory use, expensive regular expressions, missing quotas and cost amplification | Capacity, timeouts, service limits and traffic patterns |
| 37 | Configuration and deployment | Debug data, exposed management features, unsafe defaults, missing security headers and excessive privileges | Effective production settings and deployment manifests |
| 38 | Dependency and build integrity | Vulnerable components, untrusted updates, unsafe third-party scripts and missing artifact integrity | Resolved versions, advisories, build provenance and runtime use |
| 39 | Logging and alerting | Log injection, unaudited privileged actions, sensitive log fields and missing alerts | Event collection, access controls and alert delivery |
| 40 | Exceptional conditions | Fail-open decisions, incomplete rollback, internal error disclosure and inconsistent recovery | Failure behavior and downstream guarantees |
| 41 | Memory and native boundaries | Unsafe memory handling in native components, lifetime errors and unsafe bindings | Native dependencies, runtime and build settings |
| 42 | AI-enabled web features | Untrusted content affecting model instructions, excessive tool permissions, unsafe output handling and retrieval leakage | Tool permissions, data isolation and model behavior |

## Reporting scope

Use the [coverage reference](../.github/skills/sast-report/coverage.md) for family IDs, states, exclusions and unresolved scope. The [review protocol](../.github/skills/sast-report/review.md) defines how to record evidence and decisions. Missing deployment information can limit a conclusion even when a source observation is clear. A report with zero confirmed issues can still have incomplete coverage.

## Reference points

Use [OWASP ASVS 5.0.0](https://owasp.org/www-project-application-security-verification-standard/) for versioned control requirements. The [OWASP Web Top 10 2025](https://owasp.org/Top10/2025/) and [API Security Top 10 2023](https://owasp.org/API-Security/editions/2023/en/0x11-t10/) help group risks for reporting. The inventory above is a project-specific synthesis, not an official OWASP classification or a guarantee of completeness.
