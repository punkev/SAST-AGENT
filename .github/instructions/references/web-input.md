# Input handling and object data

## 1. Injection Vulnerabilities (CWE-89, CWE-94, CWE-78, CWE-918, CWE-1336)

### SQL / JPQL / HQL / MyBatis Injection (CWE-89)
- **Java**:
  - String concatenation or formatted strings in `JdbcTemplate.query()`, `Statement.executeQuery()`, `EntityManager.createNativeQuery()`, `EntityManager.createQuery()`.
  - Hibernate/JPA queries with unparameterized `SELECT ... WHERE field = ' + userInput`.
  - Dynamic `ORDER BY` or `GROUP BY` clauses with user-controlled input (prepared statements cannot parameterize column names).
  - **MyBatis Injection**: Using `${param}` (raw string substitution) instead of `#{param}` (prepared statement parameter) in XML mappers or `@Select` / `@Update` annotations.
  - **Spring Data SpEL Injection**: User input evaluated inside `@Query("... ?#{[0]} ...")`.
- **Node.js**:
  - String concatenation in raw SQL queries: `db.query("SELECT * FROM users WHERE name = '" + req.body.name + "'")`.
  - Unsafe Sequelize/TypeORM/Knex raw expressions: `sequelize.literal()`, `knex.raw()`, `prisma.$queryRawUnsafe()`.

### NoSQL Injection (CWE-943)
- **Node.js / MongoDB**:
  - Passing unvalidated objects directly into query operators: `db.collection.find({ user: req.body.username, pass: req.body.password })` where `req.body.password = { "$ne": null }`.
  - Use of `$where`, `mapReduce`, or `$accumulator` with user-supplied JavaScript strings.

### Server-Side Template Injection — SSTI (CWE-1336)
- **Java**:
  - **Thymeleaf Fragment Injection**: Returning user-controlled strings directly as view names in Spring MVC without `@ResponseBody`.
  - Unescaped rendering in Thymeleaf using `th:utext` or JSP `<%= ... %>`.
  - Freemarker / Velocity template loading from untrusted strings or parameters.
  - SpEL evaluation: `SpelExpressionParser.parseExpression(userInput).getValue()`.
- **Node.js**:
  - EJS: rendering unsanitized strings with `ejs.render(userInput, data)` instead of precompiled templates.
  - Pug / Handlebars / Nunjucks: compiling user-controlled template strings directly (`pug.compile(userInput)`).

### Command & Code Injection (CWE-78, CWE-94)
- **Java**:
  - `Runtime.getRuntime().exec(userInput)` or `new ProcessBuilder(userInput)`.
  - **JNDI Injection**: `InitialContext.lookup(userInput)` with untrusted LDAP/RMI/DNS URLs.
  - OGNL / MVEL evaluation of untrusted strings.
- **Node.js**:
  - `child_process.exec(userInput)`, `child_process.execSync(userInput)`, `child_process.spawn(userInput, { shell: true })`.
  - `eval(userInput)`, `new Function(userInput)()`, `vm.runInThisContext(userInput)`, `vm2` (known sandbox escapes).

## 2. Asynchronous & Message Queue Vulnerabilities (CWE-502, CWE-20)

### Kafka / RabbitMQ / SQS Consumer Injection & Deserialization
- **Java**:
  - `@KafkaListener`, `@RabbitListener`, `@JmsListener`, `@SqsListener` receiving untrusted payload strings without validation and passing directly into SQL/exec/XML sinks.
  - Using Java native serialization or polymorphic JSON deserialization on message queue payloads.
- **Node.js**:
  - BullMQ, KafkaJS, or `amqplib` workers parsing unvalidated message payloads and performing file system writes, child process calls, or raw database queries.

## 3. Deserialization & Software Integrity Failures (CWE-502)

- **Java**:
  - Native deserialization: `ObjectInputStream.readObject()`, `XMLDecoder.readObject()`.
  - **Jackson Polymorphic Deserialization**: `@JsonTypeInfo(use = Id.CLASS)`, `@JsonTypeInfo(use = Id.MINIMAL_CLASS)`, `ObjectMapper.enableDefaultTyping()`, or `objectMapper.activateDefaultTyping()`.
  - **SnakeYAML RCE Gadgets**: `new Yaml().load(untrustedString)` without `SafeConstructor`.
  - **XML Parsers (XXE - CWE-611)**: `DocumentBuilderFactory`, `SAXParserFactory`, `XMLInputFactory`, `TransformerFactory`, `SchemaFactory` without explicitly calling `setFeature("http://apache.org/xml/features/disallow-doctype-decl", true)`.
- **Node.js**:
  - `node-serialize.unserialize()`, `serialize-javascript`, or unsafe YAML parsers (`js-yaml.load()` on untrusted input).

## 4. Prototype Pollution & Object Manipulation (CWE-1321)

- **Node.js**:
  - Recursive object merge/extend on user input: `_.merge({}, req.body)`, `Object.assign({}, req.body)`.
  - Custom deep-clone or property assignment utility functions that do not sanitize `__proto__`, `constructor`, `prototype`.
  - Fastify / Express request body parsers without prototype pollution guards.
