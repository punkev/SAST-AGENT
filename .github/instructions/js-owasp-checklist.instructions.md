---
applyTo: "**/*.js,**/*.jsx,**/*.ts,**/*.tsx,**/*.mjs,**/*.cjs,**/*.ejs,**/*.pug,**/*.hbs"
description: Compact Node.js/TypeScript OWASP Top 10, CWE Top 25, and runtime security sink checklist.
---

# Node.js / TypeScript Security Audit Checklist

Use during **Step 1.5 (Global Config)**, **Pass 1 (Sink Discovery)**, and **Pass 2 (Bidirectional Taint)** in `@sast-js`.

| Category | CWE | High-Risk Signatures & Patterns | Safe Defense |
|---|---|---|---|
| **SQL & NoSQL Injection** | CWE-89, CWE-943 | `prisma.$queryRawUnsafe()`, `sequelize.literal()`, `knex.raw()`, TypeORM `query()`/`where()` concatenation; unvalidated `req.body` objects in MongoDB (`$where`, `$regex`, `$ne`, `$gt`, `mapReduce`) | Parameterized replacements / `$queryRaw` tagged templates; Zod/Joi primitive schema validation + strip `$` keys |
| **Command, Code & SSTI** | CWE-78, CWE-94, CWE-1336 | `child_process.exec/execSync`, `spawn(..., { shell: true })`; `eval()`, `new Function()`, `vm.runInNewContext()`, `vm2`; `ejs.render(userInput)`, `pug.compile(userInput)`, `Handlebars.compile(userInput)` | `execFile`/`spawn` with arg arrays (`shell: false`); precompiled static templates |
| **Queue Workers** | CWE-502, CWE-20 | BullMQ `new Worker()`, KafkaJS `eachMessage`, `amqplib` `channel.consume()` passing unvalidated payloads to FS, `exec`, or raw DB | Strict payload schema validation before processing |
| **Deserialization** | CWE-502 | `node-serialize.unserialize()`, `serialize-javascript`, unsafe YAML loaders (`js-yaml.load()` on untrusted data in legacy versions) | `JSON.parse()` with schema validation; `js-yaml` v4+ safe load |
| **Prototype Pollution** | CWE-1321 | `_.merge({}, req.body)`, `_.defaultsDeep()`, recursive object merge/clone without blocking `__proto__`, `constructor`, `prototype` | Schema-validated DTOs; `Object.create(null)` or explicit key allowlist |
| **Access Control & Mass Assignment** | CWE-284, CWE-639, CWE-862, CWE-915 | Express/NestJS/Next.js routes/Server Actions missing auth guards; `req.params.id` missing `req.user.id` ownership check; `Model.create(req.body)` / `Model.update(req.body)` | Auth + ownership guards on every handler; pick allowlisted DTO fields |
| **SSRF** | CWE-918 | User URLs in `fetch()`, `axios.get()`, `got()`, `http.request()`, `needle()` without hostname allowlist & IP checks | DNS resolve → block loopback/private/metadata (`169.254.169.254`) → domain allowlist + recheck redirects |
| **Path Traversal & Zip Slip** | CWE-22, CWE-29 | `fs.readFile(path.join(..., req.query.file))`, `res.sendFile(req.query.path)`; `unzipper`/`tar`/`adm-zip` extraction without prefix check | `path.basename()` + `path.resolve()` checked with `startsWith(baseDir + path.sep)` |
| **DOM & Reflected XSS** | CWE-79 | `dangerouslySetInnerHTML`, `innerHTML`, `v-html`, `document.write()`, `res.send("<html>" + input)` | Framework auto-escaping; DOMPurify; strict CSP |
| **Config, CORS, CSRF & PRNG** | CWE-16, CWE-330, CWE-338, CWE-352 | Missing `helmet`; CORS `origin: '*'` with `credentials: true` or echoing `req.headers.origin`; missing CSRF on cookie auth; `Math.random()` for tokens/OTPs | `helmet()`; explicit CORS origin allowlist; CSRF tokens + `SameSite`; `crypto.randomBytes()`/`randomInt()` |
| **ReDoS & Event-Loop Starvation** | CWE-1333, CWE-834, CWE-400, CWE-409 | `new RegExp(userInput)`; backtracking regexes; unbounded `req.pipe()`/`concat-stream`; `multer` without `limits.fileSize`; sync `JSON.parse` on huge bodies, `crypto.pbkdf2Sync`, `fs.readFileSync` in handlers; zip bombs | Linear regex + length cap; `multer({ limits })` + body size caps; async `pbkdf2` / `fs.promises`; zip size cap |
| **Concurrency / TOCTOU** | CWE-367 | Async check-then-act balance/stock/coupon updates without DB transactions/locks; `fs.existsSync` → `fs.writeFileSync` | Atomic conditional DB updates / transactions; `wx` file flags |
| **Uploads & Temp Files** | CWE-434, CWE-436, CWE-377 | Relying on `mimetype`/extension without magic bytes (`file-type`); allowing SVG/HTML uploads; `/tmp` files without `mode: 0o600` | `file-type` magic bytes + UUID rename + `Content-Disposition: attachment` |
| **Logs & Error Exposure** | CWE-117, CWE-532, CWE-209 | Concatenated user input in `winston`/`pino`/`console.log` (CRLF); logging tokens/passwords/PII; Express error middleware returning `err.stack`/SQL errors | Structured JSON logging + strip `\r\n`; redact secrets; generic error responses |
| **TLS, Cookies & Redirects** | CWE-295, CWE-319, CWE-384, CWE-601, CWE-614, CWE-1004, CWE-113, CWE-644, CWE-1385 | `NODE_TLS_REJECT_UNAUTHORIZED = '0'`, `rejectUnauthorized: false`; plaintext `redis://`; WebSocket without `Origin`/CSRF check; `res.cookie()` missing `httpOnly`/`secure`/`sameSite`; `res.redirect(req.query.url)` or Next `redirect(url)`; CRLF in `res.set()`; `X-Forwarded-Host` cache poisoning | Enforce TLS cert checks; `Origin` check on WS; domain allowlist for redirects; `__Host-` cookie flags |
