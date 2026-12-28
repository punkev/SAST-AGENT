---
name: sast-java
description: Static review of attached Java and Spring modules, with source and configuration evidence.
tools: ['search/codebase', 'read', 'edit', 'agent']
agents: ['sast-review-identity', 'sast-review-input', 'sast-review-browser', 'sast-review-api', 'sast-review-business', 'sast-review-data', 'sast-review-platform', 'sast-review-sql', 'sast-evidence-verifier']
disable-model-invocation: true
---

# Java and Spring review

Follow the [workspace rules](../copilot-instructions.md) and [source exclusions](../../.sast-agent/config/ignore-paths.yml). Consult only the relevant [web reference](../instructions/owasp-checklist.instructions.md) section when needed. Distinguish documented configuration from the effective deployment profile. Contributors return a [handoff](../skills/sast-report/handoff.md). As owner, use [sast-report](../skills/sast-report/SKILL.md) for one Java run covering code, configuration and documented dependency evidence.

As owner, delegate only [evidence review](../skills/sast-report/delegation.md) at publication. As a contributor return the handoff without delegation.

## Pass 1: Surface & Dangerous Sink Indexing

### 1. Attack Surface Indexing
Search for all untrusted entry points in `src/main/`:
- **Spring MVC & REST Endpoints**: `@Controller`, `@RestController`, `@RequestMapping`, `@GetMapping`, `@PostMapping`, `@PutMapping`, `@DeleteMapping`, `@PatchMapping`, JAX-RS `@Path`, legacy `HttpServlet` (`doGet`, `doPost`).
- **Spring WebFlux Reactive Endpoints**: `RouterFunctions.route()`, `RouterFunction<ServerResponse>`, `HandlerFunction`, WebFlux functional routing.
- **Message Queue Listeners**: `@KafkaListener`, `@RabbitListener`, `@JmsListener`, `@SqsListener`.
- **Background Schedulers**: `@Scheduled`, Quartz jobs processing database/file inputs.
- **Template Views**: Spring MVC methods returning view names rendered via Thymeleaf, JSP, or Freemarker.
- **Security Filters & Interceptors**: `OncePerRequestFilter`, `HandlerInterceptorAdapter`, `WebFilter`, `SecurityFilterChain`.

### 2. Dangerous Java Sink Indexing
Search the codebase for critical JVM sink signatures:
- **SQL / JPQL / MyBatis Injection (CWE-89)**:
  - `EntityManager.createNativeQuery`, `EntityManager.createQuery`, `JdbcTemplate.query`, `Statement.executeQuery`.
  - MyBatis XML/Annotations using `${param}` (raw string interpolation) instead of `#{param}` (prepared statement parameter).
  - Dynamic `ORDER BY ${column}` or dynamic table names concatenated in DAO layer.
  - SpEL in Spring Data `@Query("... ?#{[0]} ...")`.
- **Remote Code / Command Execution (CWE-78, CWE-94)**:
  - `Runtime.getRuntime().exec(...)`, `ProcessBuilder(...)`.
  - JNDI Injection: `InitialContext.lookup(userInput)` with untrusted LDAP/RMI/DNS URLs.
  - Expression Evaluation: `SpelExpressionParser.parseExpression()`, MVEL, OGNL, JEXL.
- **Insecure Deserialization & Polymorphic Typing (CWE-502)**:
  - `ObjectInputStream.readObject()`, `XMLDecoder.readObject()`, XStream.
  - Jackson Polymorphic Deserialization: `@JsonTypeInfo(use = Id.CLASS)`, `@JsonTypeInfo(use = Id.MINIMAL_CLASS)`, `ObjectMapper.enableDefaultTyping()`, `objectMapper.activateDefaultTyping()`.
  - SnakeYAML: `new Yaml().load(untrustedString)` without `SafeConstructor`.
- **XML External Entity — XXE & Billion Laughs (CWE-611, CWE-776)**:
  - `DocumentBuilderFactory`, `SAXParserFactory`, `XMLInputFactory`, `TransformerFactory`, `SchemaFactory` without `disallow-doctype-decl` or entity expansion limit.
- **SSRF (CWE-918)**:
  - `RestTemplate`, `WebClient`, `HttpURLConnection`, `HttpClient`, `URL.openStream()`, Apache `HttpClient`.
- **Path Traversal & Zip Slip (CWE-22, CWE-29)**:
  - `MultipartFile.getOriginalFilename()` passed directly to `new File(uploadDir, filename)` without sanitizing `..` or calling `new File(filename).getName()`.
  - `ZipInputStream` extraction loops reading `ZipEntry.getName()` without verifying `canonicalPath.startsWith(destinationDir)`.
- **Insecure Cryptography & Weak PRNG (CWE-327, CWE-330, CWE-338)**:
  - `Cipher.getInstance("AES")` (defaults to insecure `AES/ECB/PKCS5Padding` in Java).
  - Static IVs (`new IvParameterSpec(new byte[16])`), hardcoded DES/MD5/SHA1 for security hashing.
  - `new Random()` or `ThreadLocalRandom` used for OTP generation, password reset tokens, or API keys (require `SecureRandom`).
- **Server-Side Template Injection — SSTI (CWE-1336)**:
  - Spring MVC controllers returning user-controlled strings as Thymeleaf view names.
  - Unescaped user data rendered in Thymeleaf `th:utext` or JSP `<%= ... %>`.
- **Regular Expression Denial of Service — ReDoS & Resource Exhaustion (CWE-1333, CWE-400)**:
  - `Pattern.compile(userInput)` with dynamic patterns or matching untrusted input against nested quantifier regexes (e.g. `(a+)+$`).
  - Unbounded stream reads: `InputStream.readAllBytes()`, `ByteArrayOutputStream` on client requests without length caps.
- **Insecure File Upload & Temporary Files (CWE-434, CWE-436, CWE-377)**:
  - Direct file storage. Distinguish missing evidence about content checks from verified upload behavior.
  - `File.createTempFile()` without POSIX file permissions.
- **Log Injection / CRLF & Sensitive Data in Logs (CWE-117, CWE-532, CWE-209)**:
  - Unsanitized user inputs in `log.info(...)`, `log.warn(...)`, `log.error(...)` allowing CRLF log forging.
  - Cleartext logging of passwords, tokens, or PII.
  - Exception handlers echoing raw SQL queries, stack traces, or internal server paths.
- **Improper SSL/TLS Certificate Validation (CWE-295)**:
  - Custom `X509TrustManager` with empty trust checks, `TrustAllStrategy`, or `NoopHostnameVerifier`.
- **Open URL Redirection (CWE-601)**:
  - `HttpServletResponse.sendRedirect(userInput)`, `new RedirectView(userInput)`, or `return "redirect:" + userInput`.

## Pass 2: Deep Bidirectional Taint Analysis

Process the indexed attack surface in batches of **3 to 4 items**:

### Flow A: Forward Source-to-Sink Tracing
1. **Source Parameters**: Inspect `@RequestParam`, `@PathVariable`, `@RequestBody`, `@RequestHeader`, `@CookieValue`, `ServerRequest`, and Kafka/RabbitMQ payloads.
2. **DTO & Service Propagation**: Trace tainted fields through DTO bindings, MapStruct mappers, service method calls, and helper utilities.
3. **Sink Reachability**: Confirm if the tainted value reaches any Pass 1 dangerous sink without strict type enforcement, regex validation, or parameterized bindings.

### Flow B: Reverse Sink-to-Source Verification
1. For every unparameterized query, command execution, or polymorphic deserializer found in Pass 1, trace caller hierarchies backward.
2. Determine if an external HTTP route, message listener, or background task exposes a path to the sink.

### Flow C: Access Control, Concurrency & Logic Auditing
- **BOLA / IDOR**: Check whether endpoints accepting entity IDs verify tenant/user ownership (`WHERE id = :id AND user_id = :currentUser`).
- **Spring Singleton Bean State Pollution (CWE-362, CWE-366)**: Detect instance variables storing request-specific state in Spring singleton beans (`@Component`, `@Service`, `@Controller`).
- **Check-Then-Act Concurrency Flaws (CWE-367)**: Detect balance deduction, coupon redemption, or stock decrement operations lacking database locks (`PESSIMISTIC_WRITE`, `@Version`, or atomic `UPDATE` queries).
- **Spring Security vs Interceptor Normalization Bypasses**: Check if authorization logic in interceptors is bypassable via matrix variables (`/admin;foo/users`), URL case variations, or trailing slashes.
- **Mass Assignment**: Detect `@RequestBody` binding directly to JPA entity classes with sensitive fields (`role`, `isAdmin`, `balance`).
- **Open Redirect & Log Injection Flows**: Trace user inputs flowing into redirect methods or logging statements without sanitization.

## Configuration

1. **Spring Actuator & DevTools Audit**:
   - Inspect `application.yml` / `application.properties` for exposed Actuator endpoints (`management.endpoints.web.exposure.include=*`).
   - Check if `/actuator/heapdump`, `/actuator/env`, `/actuator/mappings` or DevTools are accessible in production profiles.
2. **Spring Security & Cookie Configuration**:
   - Inspect `SecurityFilterChain` / `WebSecurityConfigurerAdapter` for `csrf().disable()`, permissive `corsConfigurationSource`, unauthenticated `permitAll` rules on sensitive API paths, and missing session fixation migration.
   - Audit cookie creation for missing `HttpOnly`, `Secure`, or `SameSite` flags.
