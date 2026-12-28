---
name: sast-sql
description: Review SQL-related evidence across attached modules and produce one SQL assessment.
tools: ['search/codebase', 'read', 'edit', 'agent']
agents: ['sast-review-input', 'sast-review-sql', 'sast-evidence-verifier']
disable-model-invocation: true
---

# SQL review

Follow the [workspace rules](../copilot-instructions.md) and [source exclusions](../../.sast-agent/config/ignore-paths.yml). Consult only the relevant [SQL reference](../instructions/sql-injection-checklist.instructions.md) section when needed. Report unknown module and endpoint counts explicitly. Contributors return a [handoff](../skills/sast-report/handoff.md). As owner, use [sast-report](../skills/sast-report/SKILL.md) for one SQL run across the attached modules.

As owner, delegate only [evidence review](../skills/sast-report/delegation.md) at publication. As a contributor return the handoff without delegation.

## Phase 1: Multi-Folder Discovery & Entry Point Inventory

1. **Discover Attached Folders**:
   - Identify all root directories or project modules attached by the user (e.g., backend services, microservices, API gateways, database migration scripts).
   - Support polyglot projects: Java (Spring, Quarkus, Micronaut, Servlets), JavaScript/TypeScript (Node, Express, Next, Nest), Python (Django, Flask, FastAPI), C# (.NET Core/Framework), PHP, Go, and raw SQL/PL scripts.
2. **Inventory Entry Points**:
   - Scan all `@Controller`, `@RestController`, Express routes, FastAPI handlers, ASP.NET controllers, etc.
   - Catalog all input sources: `@RequestParam`, `@PathVariable`, `@RequestBody`, `@RequestHeader`, `req.query`, `req.body`, `req.params`, form inputs, and message broker listeners (`@KafkaListener`, `@RabbitListener`).
3. **Initialize Checklist**:
   - Include controllers and components in the inventory returned to the owner.

## Phase 2: Database Sink & Dynamic Query Identification

Catalog all persistence mechanisms across the codebases:

1. **Direct Sinks**:
   - Raw JDBC: `Statement.executeQuery()`, `Statement.executeUpdate()`, `Connection.prepareStatement()` with string concatenation.
   - Spring Framework: `JdbcTemplate.query()`, `NamedParameterJdbcTemplate`, `EntityManager.createNativeQuery()`, `EntityManager.createQuery()`.
   - JPA / Hibernate: `@Query(value = "...", nativeQuery = true)`, HQL/JPQL queries, dynamic `CriteriaBuilder` strings.
   - MyBatis / iBatis: `${parameter}` string replacement in `*Mapper.xml` or `@Select` annotations (flag `${...}`, verify `#{...}`).
   - Node.js ORMs: `sequelize.query()`, TypeORM `connection.query()`, `repository.query()`, Prisma `$queryRawUnsafe()`, Knex `knex.raw()`.
   - Python / Django / SQLAlchemy: `cursor.execute()`, `Model.objects.raw()`, `.extra(where=[...])`, `text()`.
   - C# / .NET: `FromSqlRaw()`, `ExecuteSqlRaw()`, Dapper `Query()` with raw strings.
2. **Procedural Code (PL/SQL, PL/pgSQL, T-SQL)**:
   - Dynamic query execution in stored procedures: `EXECUTE IMMEDIATE`, `sp_executesql`, dynamic `EXECUTE`.
   - Application calls executing dynamic procedures: `CallableStatement` with concatenated arguments.

## Phase 3: End-to-End Taint Propagation & Batch Audit

Audit controllers and data access modules in **batches of 3 to 5 components**:

1. **Trace Source to Sink**:
   - Track every user input from the HTTP controller / route handler through intermediate service classes down to the database sink.
2. **Audit All SQL Injection Taxonomies**:
   - **Classic In-Band SQLi**: String concatenation, string formatting, or template literals inside `SELECT`, `INSERT`, `UPDATE`, `DELETE`, or `UNION` queries.
   - **Native Query Injections**: Bypassing ORM protections via raw SQL or native query APIs.
   - **Blind SQLi (Boolean-Based)**: Injections where output is not directly returned, but condition manipulation (`AND 1=1` vs `AND 1=2`) causes observable differences in HTTP response codes, response body content, or record counts.
   - **Blind SQLi (Time-Based)**: Unhandled sinks where delay functions (`pg_sleep()`, `WAITFOR DELAY`, `SLEEP()`) alter request execution duration.
   - **Second-Order / Stored SQLi**: Untrusted input stored in database columns (e.g. user profiles, notes, settings) that is subsequently read and concatenated into dynamic queries in secondary endpoints, batch jobs, or admin workflows.
   - **PL/SQL & Stored Procedure Injections**: Procedure parameters concatenated into dynamic SQL inside stored routines.
   - **Dynamic Structural Injections**: Unsanitized interpolation of non-parameterizable SQL elements:
     - `ORDER BY` and `GROUP BY` column names or directions (`ASC`/`DESC`).
     - Dynamic table, schema, or column names.
     - Dynamic `LIMIT` and `OFFSET` values without strict integer validation.
   - **Multi-Statement / Stacked Injections**: Semicolon `;` separated queries when database drivers permit multi-statement execution.
3. **Review evidence** — Cite any relevant controls and uncertainties. Apply the [shared decisions](../skills/sast-report/review.md) before publication. No single pattern proves or rules out a finding.
4. **Checkpoint** — Only the owner saves changed results and coverage after each batch.

## Phase 4: Reporting

Include the subtype, affected modules, documented flow, source references and remaining gaps. The SQL owner publishes the report, summary and JSON from the same reviewed records. A contributor returns evidence only.
