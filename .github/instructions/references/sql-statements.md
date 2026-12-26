# Statement types and structure

## Statement references

### E. Blind & Inferential SQL Injection (Boolean & Time-Based)
- [ ] **Boolean-Based Blind**:
  - Queries where input alters conditional branch logic (`AND 1=1` vs `AND 1=2`), leading to observable differences in HTTP response codes, response body content, JSON message states, or record pagination.
- [ ] **Time-Based Blind / Heavy Query Injection**:
  - Sinks where output is discarded (e.g., logging queries, background analytics, asynchronous updates, token validation), but injected delays (`SLEEP()`, `pg_sleep()`, `WAITFOR DELAY`, or CPU-heavy regular expressions) alter server response latency.

### F. Second-Order / Stored SQL Injection
- [ ] **Database-to-Query Propagation**:
  - Unsanitized input stored in a database column (e.g., user profile name, user agent, address, organization title) that is later read and used in an unparameterized SQL statement in a secondary routine, admin dashboard, batch reporting task, or background worker.
- [ ] **Queue / Event-to-Query Propagation**:
  - Data received via message brokers (Kafka, RabbitMQ, SQS) originating from user input, inserted into dynamic queries downstream without parameter binding.

### G. Dynamic Structural Injection (Identifiers, Clauses & Aggregates)
- [ ] **`ORDER BY` & `GROUP BY` Injection**:
  - Parameterized queries (`?` or `:param`) do not parameterize table names, column names, or sort orders in ANSI SQL.
  - Application accepting `sortBy`, `sortDirection`, or `groupBy` from HTTP query parameters and directly interpolating them into SQL: `"ORDER BY " + sortField + " " + sortDir`.
- [ ] **Dynamic Table / Schema Name Injection**:
  - Multi-tenant applications dynamically switching table names or schemas via string concatenation based on tenant IDs or user headers.
- [ ] **Dynamic Column Selection**:
  - APIs accepting dynamic projections (`fields=id,name,email`) concatenating fields directly into the `SELECT ...` clause without allowlist validation.
- [ ] **Dynamic `IN (...)` Clause Construction**:
  - Manually joining array elements with commas into a string concatenated into an `IN (...)` clause instead of binding individual query parameters.
- [ ] **Pagination (`LIMIT` / `OFFSET`) Injection**:
  - Concatenating page size or offset parameters without casting to strict integers.

### H. Multi-Statement & Stacked Query Injections
- [ ] Multiple statements per operation. Keep environment assumptions separate from verified behavior.
