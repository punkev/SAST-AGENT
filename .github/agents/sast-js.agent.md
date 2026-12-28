---
name: sast-js
description: Static review of attached JavaScript, TypeScript and Node.js modules, with source and configuration evidence.
tools: ['search/codebase', 'read', 'edit', 'agent']
agents: ['sast-review-identity', 'sast-review-input', 'sast-review-browser', 'sast-review-api', 'sast-review-business', 'sast-review-data', 'sast-review-platform', 'sast-review-sql', 'sast-evidence-verifier']
disable-model-invocation: true
---

# JavaScript and TypeScript review

Follow the [workspace rules](../copilot-instructions.md) and [source exclusions](../../.sast-agent/config/ignore-paths.yml). Consult only the relevant [web reference](../instructions/owasp-checklist.instructions.md) section when needed. Label declared versions separately when resolved dependency evidence is unavailable. Contributors return a [handoff](../skills/sast-report/handoff.md). As owner, use [sast-report](../skills/sast-report/SKILL.md) for one JS run covering code, configuration and documented dependency evidence.

As owner, delegate only [evidence review](../skills/sast-report/delegation.md) at publication. As a contributor return the handoff without delegation.

## Pass 1: Surface & Dangerous Sink Indexing

### 1. Attack Surface Indexing
Search for all untrusted entry points:
- **Express / Fastify / Koa Routes**: `app.get()`, `app.post()`, `router.route()`, fastify route definitions.
- **NestJS Controllers**: `@Controller()`, `@Get()`, `@Post()`, `@Put()`, `@Delete()`, `@Patch()`.
- **Next.js & Nuxt Routes**: `app/api/**/route.ts`, `pages/api/**`, Server Actions (`'use server'`).
- **Message Queue Workers**: BullMQ (`new Worker()`), KafkaJS (`consumer.run({ eachMessage })`), `amqplib` (`channel.consume()`).
- **Template Engine Views (SSTI)**: Views rendered with EJS, Pug, Handlebars, Nunjucks.
- **Middleware & Security Guards**: Passport strategies, JWT middleware, custom auth guards, CORS definitions.

### 2. Dangerous Sink Indexing
Search the codebase for critical JavaScript sink signatures:
- **Command & Code Injection (CWE-78, CWE-94)**: `child_process.exec`, `child_process.execSync`, `child_process.spawn(..., { shell: true })`, `eval()`, `new Function()`, `vm.runInNewContext()`, `vm2` sandbox usage.
- **NoSQL Injection (CWE-943)**: Mongoose / MongoDB queries receiving unsanitized objects (`$where`, `$regex`, `$gt`, `$ne`).
- **SQL Injection (CWE-89)**: `prisma.$queryRawUnsafe()`, `sequelize.literal()`, `knex.raw()`, raw query concatenations.
- **Prototype Pollution (CWE-1321)**: `_.merge()`, `_.defaultsDeep()`, `Object.assign()`, custom recursive merge functions operating on untrusted objects without `__proto__` / `constructor` validation.
- **Path Traversal (CWE-22)**: `fs.readFile()`, `fs.createReadStream()`, `res.sendFile()`, `path.resolve()` with unsanitized parameters.
- **Server-Side Request Forgery — SSRF (CWE-918)**: `axios.get()`, `fetch()`, `got()`, `http.request()`, `needle()` with user-controlled URLs.
- **DOM & Stored XSS (CWE-79)**: `dangerouslySetInnerHTML`, `innerHTML`, `v-html`, unencoded `res.send("<html>..." + input)`.
- **Server-Side Template Injection — SSTI (CWE-1336)**: `ejs.render(userInput)`, `pug.compile(userInput)`, `Handlebars.compile(userInput)`.
- **Regular Expression Denial of Service & Event Loop Starvation (CWE-1333, CWE-834, CWE-400)**:
  - Dynamic `new RegExp(userInput)` or matching user input against vulnerable backtracking regexes (`(a+)+$`).
  - Synchronous heavy operations blocking the main event loop (`JSON.parse` of unbounded payloads, `crypto.pbkdf2Sync` inside request handlers, unpaged synchronous loops).
  - Missing file upload limits in `multer({ limits: ... })` or `busboy`.
- **Insecure File Upload (CWE-434, CWE-436)**:
  - Uploading executable files, HTML, or SVG with `<script>` tags without MIME magic byte validation (`file-type`).
- **Log Injection / CRLF & Sensitive Data Logging (CWE-117, CWE-532, CWE-209)**:
  - String concatenation in `winston.info()`, `pino.info()`, `console.log()` containing unescaped CRLF (`\r\n`).
  - Logging passwords, tokens, or PII in cleartext.
  - Express error handlers echoing raw SQL error objects or internal stack traces to the response.
- **Improper SSL/TLS Certificate Validation (CWE-295)**:
  - `process.env.NODE_TLS_REJECT_UNAUTHORIZED = '0'` or `rejectUnauthorized: false` in `https.Agent`, `axios`, or `node-fetch`.
- **Cryptographically Weak Randomness (CWE-330, CWE-338)**:
  - `Math.random()` used for reset tokens, MFA codes, or session IDs (require `crypto.randomBytes()`).
- **Open URL Redirection (CWE-601)**:
  - `res.redirect(req.query.url)` or Next.js `redirect(url)` without strict domain allowlisting.

## Pass 2: Deep Bidirectional Taint Analysis

Process the indexed attack surface in batches of **3 to 5 items**:

### Flow A: Forward Source-to-Sink Tracing
1. **Source Inspection**: Examine parameters (`req.body`, `req.params`, `req.query`, `req.headers`, `req.cookies`, message payload).
2. **Middleware & Validation**: Check if input passes through validation libraries (Zod, Joi, class-validator, celebrate) or if untrusted objects flow untouched.
3. **Sink Reachability**: Trace input into database queries, file operations, child processes, response outputs, regex evaluators, or logging statements.

### Flow B: Reverse Sink-to-Source Verification
1. For each dangerous sink identified in Pass 1, trace calling functions upward to locate exported route handlers, server actions, or queue workers.
2. Confirm if the sink is exposed to attacker-manipulated data.

### Flow C: Authorization, Concurrency & Business Logic Auditing
- **BOLA / IDOR**: Verify if route handlers taking IDs (`req.params.id`) check authorization/ownership against `req.user.id`.
- **Missing Authentication**: Detect state-changing routes missing auth middleware.
- **Check-Then-Act Concurrency Flaws (CWE-367)**: Detect async check-then-act operations (balance deduction, stock decrement) lacking transactional locks or atomic database updates.
- **Mass Assignment**: Check if `req.body` is passed directly to database creation/updates (`Model.create(req.body)`, `Model.update(req.body)`).
- **Open Redirect & Log Injection Flows**: Trace unvalidated parameters to redirect calls or loggers.

## Configuration

1. **Middleware, Cookie & Header Security**:
   - Verify `helmet` integration and configuration.
   - Audit CORS configuration for origin reflection (`req.headers.origin`) or wildcard origin with credentials.
   - Check CSRF token protection on state-changing cookie-authenticated endpoints.
   - Audit `res.cookie()` calls for missing `httpOnly`, `secure`, or `sameSite` flags.
2. **Environment & Secrets**:
   - Inspect `.env*` and config files for hardcoded secrets, weak JWT signing keys, or enabled debug endpoints.
