---
applyTo: "**/.sast-agent/output/**/SQL Check Run */findings.md"
description: Dedicated SQL injection finding template (FINDING-SQL-NNN) with Mermaid dataflow, non-technical justification, and mandatory Burp PoC.
---

# Dedicated SQL Injection Finding Format (`FINDING-SQL-{NNN}`)

Use this structure for all SQL injection vulnerabilities discovered by `@sast-sql` (Classic, Blind, 2nd-Order, Native Query, PL/SQL, ORM, Dynamic Clauses).

**Mandatory Requirements for Every SQL Finding:**
1. Clickable file and line number hyperlink.
2. Vulnerable code snippet directly from the codebase + refactored secure fix.
3. Sample Burp Suite raw HTTP request (**ALWAYS required regardless of severity**).
4. Mermaid dataflow flowchart tracing Front-End User ➔ Controller ➔ Service ➔ Repository/DAO ➔ DB.
5. Non-technical plain-English explanation (why it occurred + business risk).

````markdown
## FINDING-SQL-{NNN}: {Title} [{SEVERITY}]

**Injection Sub-Type**: {Native Query | Blind (Time/Boolean) | 2nd Order | PL/SQL Stored Procedure | Classic In-Band | Dynamic Clause/Identifier}
**Severity**: `{CRITICAL | HIGH | MEDIUM | LOW}`
**CWE**: `CWE-89` (SQL Injection) | **OWASP**: A03:2021-Injection
**File**: [`{relative/path/to/file.ext}:L{start}-L{end}`](file:///{absolute_path}#L{start}-L{end})
**Endpoint / Component**: `{HTTP_METHOD} {route}` → `{ClassName}.{methodName}()`

### Dataflow Flowchart (Front-End User to Database)
```mermaid
flowchart TD
    A["Front-End User / Client\n(Submits HTTP request)"] -->|Untrusted param: '{param_name}'| B["Controller / Route Handler\n({ControllerFile}:L{line})"]
    B -->|Transfers unvalidated input| C["Service / Business Layer\n({ServiceFile}:L{line})"]
    C -->|Concatenates raw input into SQL string| D["Repository / DAO Sink\n({RepositoryFile}:L{line})"]
    D -->|Executes dynamic unparameterized query| E["Database Engine\n({DB_Engine} Execution)"]
```

### Non-Technical Justification (Why This Occurred & Business Risk)
{Plain-English explanation for management, product owners, and auditors: (1) how user text was mixed into database commands, and (2) what unauthorized data theft, tampering, or auth bypass is possible.}

### Request / Control Flow Trace
1. {Entry point parameter binding with file and line}
2. → {Service layer invocation passing input}
3. → {Database sink executing dynamic query with file and line} — **SINK**

### Vulnerable Code
```{language}
{Actual vulnerable code snippet from the codebase}
```

### Secure Code Fix
```{language}
{Corrected implementation using parameterized queries, PreparedStatement, or allowlist}
```

### Remediation Steps
1. {Specific coding change required}
2. {Verification / regression test step}

### Burp Suite Sample Request (Mandatory for Every Finding)
```http
{RAW_HTTP_METHOD} {path_with_query_or_body} HTTP/1.1
Host: {target_host}
User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64)
Content-Type: {application/json | application/x-www-form-urlencoded}
Authorization: Bearer {token_placeholder_if_auth_required}

{request_body_with_injection_test_parameter}
```
**Vulnerable Parameter / Header**: `{parameter_name}`
**Expected Behavior**: {What the server responds with, illustrating how input altered query structure}

---
````
