---
description: Compact fix verification checklists and verdict decision matrix for @sast-retest (loaded on demand by @sast-retest).
---

# Retest Verification Methodology & Checklist

Apply this methodology before assigning any verdict in `@sast-retest`:

## 1. Pre-Verification & Relocation
1. Parse issue `.md` or prior `findings.json` (Name, CWE, Steps/Entry Point, Affected Files, Target Host) and cluster issues by affected file/module.
2. Enforce `.sast-agent/config/ignore-paths.yml` during workspace/sibling searches.
3. Read ±40 lines around reported code; if lines shifted, search within the file; if moved/renamed/deleted, search by class/function/route and document the relocation or removal.

## 2. Vulnerability-Specific Fix Verification Matrix

| Vulnerability | CWE | Required Fix Verification Checks |
|---|---|---|
| **SQL Injection** | CWE-89 | String concat/interpolation removed across ALL query paths & callers; parameterized `?`/`:param`/`#{param}`/`$queryRaw` in place; dynamic identifiers (`ORDER BY`/table/column) validated via strict allowlist; zero MyBatis `${...}` remaining. |
| **XSS** | CWE-79 | Context-aware output encoding enabled; `th:utext`/`<%- %>`/`{{{...}}}`/`dangerouslySetInnerHTML` removed or sanitized; correct `Content-Type` (no `text/html` on JSON APIs); CSP applied; covers HTML body, attribute, JS, URL contexts. |
| **SSTI / OGNL** | CWE-1336, CWE-917 | User input never compiled/evaluated as template or OGNL (`%{...}`, `ValueStack`, `SpelExpressionParser`); static/trusted view names; sandboxing/`SimpleEvaluationContext` enabled; Struts DMI disabled. |
| **SSRF** | CWE-918 | Destination validated against allowlist; DNS resolved **before** check (rebinding safe); private/loopback/metadata IPs (`127.0.0.1`, `10/8`, `172.16/12`, `192.168/16`, `169.254.169.254`, `fd00::/8`) blocked; protocols restricted to `http`/`https`; redirects re-validated. |
| **Deserialization / XXE** | CWE-502, CWE-611 | Unsafe deserializers removed (`ObjectInputStream`, `enableDefaultTyping`, `Id.CLASS`/`MINIMAL_CLASS`, unsafe YAML); strict type allowlists/validators applied; XML `disallow-doctype-decl=true` + entity limits set. |
| **Path Traversal / Zip Slip** | CWE-22, CWE-29 | `../`, `..\\`, URL-encoded traversals blocked; canonical path checked *before* I/O with `canonicalPath.startsWith(baseDirCanonical + File.separator)`; Zip Slip entry path check + randomized storage filename. |
| **RCE / Command Injection** | CWE-78, CWE-94 | `Runtime.exec`, `ProcessBuilder` shell strings, `eval()`, `Function()`, `child_process.exec` removed or converted to parameterized arg arrays (`shell: false`); SpEL/EL/JNDI restricted (`formatMsgNoLookups=true`). |
| **Broken Access / IDOR** | CWE-639, CWE-284 | Resource-level ownership/tenant authorization enforced at service/repository layer (`WHERE id = :id AND user_id = :currentUser`), not just authentication or controller checks. |
| **Race Condition / TOCTOU** | CWE-367 | Check-then-act replaced with DB-level atomicity (`SELECT ... FOR UPDATE`, `PESSIMISTIC_WRITE`, `@Version`, or `UPDATE ... WHERE balance >= :amt`), not app-only locks. |
| **Hardcoded Secrets** | CWE-798 | Literal secret removed from code/configs; loaded dynamically via KMS/Vault/env vars; exposed key rotated; test fixtures strictly isolated and non-functional in prod. |
| **File Upload** | CWE-434 | Magic bytes verified (`Tika`/`file-type`, not just extension/`Content-Type`); randomized non-executable name stored outside web root with `Content-Disposition: attachment`; file size limits enforced. |
| **ReDoS** | CWE-1333 | Nested-quantifier/backtracking regex replaced with linear pattern; regex timeout + input length cap enforced prior to matching. |
| **Log / CRLF Injection** | CWE-93, CWE-117 | `\r`, `\n`, and control chars stripped or structured JSON logging enabled before log writes; sensitive PII/tokens redacted. |
| **Weak Crypto / PRNG** | CWE-327, CWE-338 | `AES-ECB`/MD5/SHA1 replaced (`AES-GCM`, BCrypt/Argon2, key >= 256/2048-bit); `SecureRandom`/`crypto.randomBytes()` used instead of `Random`/`Math.random()`; unique non-static IVs/nonces. |
| **Open Redirect** | CWE-601 | Redirect target parsed and host verified against strict domain allowlist (not prefix `startsWith`); protocol-relative `//evil.com` blocked. |

## 3. Universal Fix Quality Gates & Verdict Matrix

Before finalizing, check all 5 gates: **(1) Completeness** (all paths + sibling files patched), **(2) Correctness** (parameterization/allowlists before the sink, not weak blocklists), **(3) Bypass Resistance** (double encoding, alt HTTP methods/content-types, null/empty edges), **(4) No Regression** (no stack trace/info leaks), and **(5) Defense in Depth**.

| Scenario | Verdict |
|---|---|
| All checklist items & gates pass; no unpatched siblings or bypasses | ✅ **FIXED** |
| Remediation applied, but 1+ paths, sibling files, or bypass vectors remain | ⚠️ **PARTIALLY FIXED** |
| Core vulnerable pattern persists or fix is ineffective | ❌ **NOT FIXED** |
| Fix depends on runtime config, external gateway, or timing unprovable statically | 🔍 **INCONCLUSIVE** |
