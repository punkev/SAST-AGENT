# Configuration, resources and concurrency

## 9. Security Misconfiguration & Cryptographic Failures (CWE-16, CWE-327, CWE-798)

- **Java Cryptography Defaults**:
  - Calling `Cipher.getInstance("AES")` without specifying mode (defaults to insecure **`AES/ECB/PKCS5Padding`** in Java).
  - Using static IVs (`new IvParameterSpec(new byte[16])`) or weak RNGs (`java.util.Random`) for tokens.
  - MD5 / SHA-1 used for password hashing.
- **Spring Actuator & DevTools Exposure**:
  - `management.endpoints.web.exposure.include=*` exposing `/actuator/heapdump`, `/actuator/env`, `/actuator/mappings`, `/actuator/threaddump`.
  - DevTools active in production classpath or remote debug enabled.
- **Node.js Security Misconfiguration**:
  - Permissive CORS (`Access-Control-Allow-Origin: *` with credentials enabled or reflecting `req.headers.origin`).
  - Disabled CSRF on session-authenticated applications.
  - Missing security headers (`Helmet`, `Strict-Transport-Security`, `Content-Security-Policy`).

## 10. Resource Exhaustion, ReDoS & Denial of Service (CWE-400, CWE-1333, CWE-776, CWE-409, CWE-834)

### Regular Expression Denial of Service — ReDoS (CWE-1333)
- **Java**:
  - `Pattern.compile(userInput)` with untrusted dynamic regexes.
  - Applying regular expressions with nested quantifiers (e.g., `(a+)+$`, `(a|aa)+$`, `([a-zA-Z0-9]+)*$`) on untrusted long input strings without execution timeouts.
- **Node.js**:
  - Dynamic `new RegExp(req.query.pattern)` or regex matching on user input using vulnerable backtracking expressions.
  - Vulnerable third-party validation patterns in `validator.js`, `moment`, or custom parsing functions.

### Unbounded Stream & Memory Starvation (CWE-400, CWE-834)
- **Java**:
  - Reading unbounded streams: `InputStream.readAllBytes()`, `ByteArrayOutputStream` on client input without explicit byte limits or chunking.
  - Missing upload size limits (`spring.servlet.multipart.max-file-size` / `spring.servlet.multipart.max-request-size` disabled or set to `-1`).
- **Node.js**:
  - Unbounded stream buffering (`req.pipe()`, `concat-stream`, `busboy` / `multer` without `limits: { fileSize: ... }`).
  - **Event-Loop Starvation (CWE-834)**: Synchronous compute operations on the main event loop handling large user payloads (`JSON.parse` of huge strings, synchronous crypto `crypto.pbkdf2Sync` in request handlers, synchronous file I/O `fs.readFileSync` on user routes).

### Decompression Bombs & XML Expansion (CWE-409, CWE-776)
- **Java / Node.js**:
  - **Zip Bombs**: Uncompressed byte threshold missing in archive extraction (allowing small payloads to extract gigabytes of zeroes).
  - **XML Billion Laughs**: Parsing untrusted XML without entity expansion limits (`EntityExpansionLimit`).

## 11. Concurrency, Race Conditions & State Pollution (CWE-362, CWE-367, CWE-366)

### Spring Singleton Bean State Pollution (CWE-362, CWE-366)
- **Java**:
  - Mutable instance fields in Spring singleton beans (`@Controller`, `@RestController`, `@Service`, `@Component`) storing request-specific state (e.g. `private String currentUserId;`, `private User currentUser;`).
  - Concurrent requests overwrite singleton instance state, causing data leakage and cross-tenant privilege escalation.

### Check-Then-Act Concurrency Flaws / Double-Spend (CWE-367)
- **Java & Node.js**:
  - Checking account balances, coupon usage, gift card redemption, or inventory stock in one operation and updating it in another.
  - Missing pessimistic locking (`SELECT ... FOR UPDATE` / `@Lock(LockModeType.PESSIMISTIC_WRITE)`), optimistic locking (`@Version`), or atomic database updates (`UPDATE users SET balance = balance - :amount WHERE id = :id AND balance >= :amount`).
  - File existence checks followed by file creation/writing (`fs.existsSync` -> `fs.writeFileSync`) without atomic file descriptors.
