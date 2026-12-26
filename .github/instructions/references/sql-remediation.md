# Remediation guidance

## 2. Secure Remediation Best Practices

For every identified vulnerability, recommend the appropriate defensive pattern:

1. **Strict Parameterization (Prepared Statements)**:
   - Java: Use named parameters in Spring Data (`@Query("SELECT u FROM User u WHERE u.username = :username")`) or `PreparedStatement`.
   - Node.js: Use replacement arrays or objects (`sequelize.query('SELECT * FROM users WHERE id = ?', { replacements: [id] })`).
   - Python: Pass parameter tuples (`cursor.execute("SELECT * FROM users WHERE id = %s", (user_id,))`).
2. **Allowlist Mapping for Identifiers & Clauses**:
   - When parameterization is not supported by SQL syntax (table names, column names, `ORDER BY`, `ASC`/`DESC`), enforce a strict server-side allowlist / enum map.
3. **ORM Built-In Safe Query APIs**:
   - Use CriteriaBuilder, QueryDSL, or type-safe ORM query builder methods instead of raw string queries.
4. **Stored Procedure Security**:
   - Use parameter binding (`USING` clause in PostgreSQL/PL/pgSQL, parameter arrays in `sp_executesql`).
5. **Least Privilege Database Accounts**:
   - Configure web application database connections with minimal required privileges (prevent schema alteration, stored procedure creation, file access).
