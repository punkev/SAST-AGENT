# Sessions, navigation and caching

## 15. Weak Randomness, Session Lifecycle & Cookie Security (CWE-330, CWE-338, CWE-384, CWE-613, CWE-1004, CWE-614)

### Cryptographically Weak Randomness (CWE-330, CWE-338)
- **Java**:
  - Using `java.util.Random` or `ThreadLocalRandom` to generate security-sensitive values (password reset tokens, MFA OTP codes, API keys, session identifiers).
- **Node.js**:
  - Using `Math.random()` to generate tokens, OTPs, or cryptographic keys.

### Session Fixation & Insufficient Invalidation (CWE-384, CWE-613)
- **Java & Node.js**:
  - Failing to invalidate the existing session and assign a new session ID upon successful user login (`request.changeSessionId()` or Spring Security `sessionManagement().sessionFixation().migrateSession()`).
  - Stateless JWT implementations with no revocation blacklist / JTI tracking on logout or password change.

### Missing Cookie Security Flags & Insecure Prefixes (CWE-1004, CWE-614)
- **Java & Node.js**:
  - Setting session or authentication cookies without `HttpOnly`, `Secure`, and `SameSite=Lax` or `SameSite=Strict`.
  - Omitting secure cookie prefixes (`__Host-` or `__Secure-`) for sensitive domain-wide cookies.

## 16. Open Redirect & HTTP Response Splitting (CWE-601, CWE-113, CWE-644)

### Open URL Redirection (CWE-601)
- **Java**:
  - Passing untrusted user parameters directly to `response.sendRedirect(returnUrl)` or Spring MVC `new RedirectView(returnUrl)` / `return "redirect:" + returnUrl;` without strict domain allowlisting.
- **Node.js**:
  - Passing unvalidated query parameters to `res.redirect(req.query.target)` or Next.js `redirect(url)`.

### HTTP Response Splitting & Header Injection (CWE-113)
- **Java & Node.js**:
  - Writing user input containing unescaped `\r\n` into HTTP response headers (`response.setHeader("X-Custom", userInput)`, `res.set("X-User", req.query.name)`).

### Web Cache Deception & Cache Poisoning (CWE-644)
- **Java & Node.js**:
  - Static caching rules combined with dynamic endpoints where unkeyed headers (e.g. `X-Forwarded-Host`, `X-Original-URL`) are reflected in cached responses.
