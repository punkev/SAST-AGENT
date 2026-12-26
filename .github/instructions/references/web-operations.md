# File handling, logs and transport

## 12. Insecure File Upload & Temporary File Handling (CWE-434, CWE-436, CWE-377, CWE-378)

### Unrestricted File Upload & Extension Bypass (CWE-434, CWE-436)
- **Java & Node.js**:
  - Uploading executable scripts (JSP, HTML, SVG with `<script>` tags, `.phtml`, `.phar`, `.shtml`) to web-accessible directories or public S3 buckets.
  - Relying exclusively on client-supplied `Content-Type` headers or file extensions without verifying magic bytes (`Apache Tika`, `file-type`).
  - Blacklist-based extension filtering (bypassed via `.jspx`, `.pht`, double extensions `.jpg.php`, or case manipulation).

### Insecure Temporary File Creation (CWE-377, CWE-378)
- **Java**:
  - Temporary file permissions. Record actual permissions only when supported by evidence. The API name alone does not establish who can read a file.
- **Node.js**:
  - Writing temporary files in `/tmp` without strict file modes (`mode: 0o600`).

## 13. Log Injection, Sensitive Data Exposure & Error Handling (CWE-117, CWE-532, CWE-209)

### Log Injection / Log Forging (CRLF Injection - CWE-117)
- **Java & Node.js**:
  - Writing unescaped user inputs directly to logs: `logger.info("Failed login for user: " + username)`.
  - Attackers inject `\r\n` (CRLF) characters to forge fraudulent log entries, mask intrusion traces, or inject malicious escape codes into log viewing terminals.

### Sensitive Information in Logs (CWE-532)
- **Java & Node.js**:
  - Logging passwords, credit card numbers, Social Security numbers, session tokens, JWTs, or API keys in debug/info logs: `logger.debug("Request payload: " + requestBody)`.

### Verbose Error Message Information Disclosure (CWE-209)
- **Java & Node.js**:
  - `@ExceptionHandler` methods or Express error middleware echoing raw exception messages (`e.getMessage()`), stack traces, raw SQL queries, or internal file paths to client HTTP responses.

## 14. SSL/TLS Validation, Insecure Transport & WebSockets (CWE-295, CWE-319, CWE-1385)

### Improper SSL/TLS Certificate Validation (CWE-295)
- **Java**:
  - Implementing custom `X509TrustManager` with empty `checkServerTrusted()` and `checkClientTrusted()` methods (trusting all certificates).
  - Setting `HostnameVerifier` to return `true` unconditionally (`NoopHostnameVerifier`).
- **Node.js**:
  - Setting `process.env.NODE_TLS_REJECT_UNAUTHORIZED = '0'` or passing `rejectUnauthorized: false` in `https.Agent`, `axios`, `got`, or `fetch` options.

### Insecure Internal Transport (CWE-319)
- **Java & Node.js**:
  - Transmitting sensitive authentication tokens or credentials over plaintext HTTP or unencrypted internal socket connections.
  - Plaintext database or Redis cache connections (`useSSL=false`, `redis://` instead of `rediss://`) transmitting session data across untrusted networks.

### Cross-Site WebSocket Hijacking — CSWSH (CWE-1385)
- **Java & Node.js**:
  - WebSocket handshakes relying on session cookies without validating the `Origin` header or requiring a one-time anti-CSRF token.
