# Data access and persistence

## 1. SQL Injection Taxonomy & Vulnerability Patterns

### A. Classic In-Band SQL Injection (String Concatenation & Formatting)
- [ ] **Direct String Concatenation**: SQL queries constructed using string addition (`"SELECT * FROM users WHERE username = '" + username + "'"`).
- [ ] **String Formatting & Interpolation**: Use of `String.format()`, f-strings, template literals (`` `SELECT * FROM ${table} WHERE id = ${id}` ``), `printf`, or `%s` specifiers in SQL strings.
- [ ] **StringBuilder / StringBuffer**: Iterative concatenation in loops or conditional query builders without parameter binding.
- [ ] **UNION-Based Injections**: User input reflected in queries allowing `UNION SELECT` to extract arbitrary table data.
- [ ] **Error-Based Injections**: Unhandled SQL exceptions returning database error banners, query syntax details, or error-based extraction payloads.

### B. Native Query Injections & Framework Sinks
- [ ] **Java / Spring JPA Native Queries**:
  - `@Query(value = "SELECT ... " + :input, nativeQuery = true)` with string concatenation.
  - `entityManager.createNativeQuery("SELECT ... " + userInput)`.
  - `jdbcTemplate.query("SELECT ... " + userInput, ...)`, `jdbcTemplate.execute(...)`, `namedParameterJdbcTemplate`.
  - Hibernate session: `session.createSQLQuery(...)` or `session.createNativeQuery(...)`.
- [ ] **Java Persistence Query Language (JPQL) & HQL Injection**:
  - String concatenation in `entityManager.createQuery("FROM User WHERE name = '" + name + "'")`.
  - Dynamic JPQL path traversal, entity property injection, or HQL function abuse.
- [ ] **Node.js / TypeScript ORMs & Drivers**:
  - Raw SQL queries in Sequelize: `sequelize.query("SELECT * FROM ... " + input)`.
  - Raw SQL in TypeORM: `connection.query(...)`, `repository.query("... " + input)`, `createQueryBuilder().where("name = " + input)`.
  - Raw SQL in Prisma: `prisma.$queryRawUnsafe(...)` instead of `prisma.$queryRaw`.
  - Knex.js raw queries: `knex.raw("... " + input)`.
  - Direct database driver queries: `pg.query(...)`, `mysql.query(...)`, `sqlite3.all(...)` with concatenated strings.
- [ ] **Python (Django / SQLAlchemy / Flask)**:
  - Django `raw("... " + input)` or `.extra(where=["... " + input])`.
  - SQLAlchemy `text("... " + input)` executed directly without parameter dicts.
- [ ] **C# / .NET (Entity Framework / Dapper)**:
  - EF Core `FromSqlRaw("... " + input)` without format placeholders (`FromSqlInterpolated`).
  - Dapper raw string executions without anonymous parameter objects.
- [ ] **Go (database/sql / GORM)**:
  - `db.Exec(fmt.Sprintf("...", input))` or `db.Raw(fmt.Sprintf("...", input))`.
  - GORM `Where("name = " + input)` instead of `Where("name = ?", input)`.
- [ ] **PHP (PDO / mysqli)**:
  - `$pdo->query("SELECT ... " . $input)` instead of `$pdo->prepare()`.
  - `$mysqli->query("SELECT ... " . $input)`.

### C. MyBatis / iBatis Sinks
- [ ] **`${parameter}` Substitution vs `#{parameter}`**:
  - Inspection of XML mapper files (`*Mapper.xml`) and `@Select` / `@Update` annotations.
  - Misuse of `${var}` (direct text replacement) instead of `#{var}` (parameterized placeholder) in `WHERE`, `IN`, `ORDER BY`, or `LIKE` clauses.
  - Unsafe `LIKE` handling: `LIKE '%${search}%'` instead of `LIKE CONCAT('%', #{search}, '%')`.

### D. PL/SQL, PL/pgSQL & Stored Procedure/Function Injections
- [ ] **Dynamic SQL in Oracle PL/SQL**:
  - Dynamic queries constructed in `EXECUTE IMMEDIATE 'SELECT ... ' || p_input`.
  - Unsafe `DBMS_SQL` dynamic cursor operations.
  - Procedure parameters passed unescaped to database utility packages.
- [ ] **Dynamic SQL in PostgreSQL (PL/pgSQL)**:
  - `EXECUTE 'SELECT ... ' || quote_ident(or raw input)` without proper `format('%I', ...)` identifier escaping or `USING` parameter clauses.
- [ ] **Dynamic SQL in Microsoft SQL Server (T-SQL)**:
  - `EXEC('SELECT ... ' + @input)` or dynamic calls to `sp_executesql` concatenating parameters into the SQL string instead of passing them in the parameter definition list.
- [ ] **Stored Procedure Invocation from App Code**:
  - Application code concatenating user input directly into procedure invocation calls: e.g. `CallableStatement cstmt = conn.prepareCall("{call proc('" + input + "')}");`.
