# Identity and connection credentials

## 5. Authentication, Tokens, JWT & Session Secrets

- **JWT Signing Keys**:
  - `Jwts\.parser\(\)\.setSigningKey\(\s*["'][^"'\s]{8,}["'](\.getBytes\(\))?\s*\)`
  - `jwt\.sign\([^,]+,\s*['"][^'"]{8,}['"]\s*\)`
  - `jwt\.verify\([^,]+,\s*['"][^'"]{8,}['"]\s*\)`
- **JSON Web Tokens (Raw JWT String Literals)**:
  - `eyJh[a-zA-Z0-9_\-]+\.eyJh[a-zA-Z0-9_\-]+\.[a-zA-Z0-9_\-]+`
- **Basic Auth / Base64 Encoded Strings**:
  - `Basic\s+[a-zA-Z0-9+/=]{16,}`
  - `Authorization:\s*Basic\s+[a-zA-Z0-9+/=]{16,}`
- **Session & Cookie Signing Secrets**:
  - `express-session`: `secret:\s*['"][^'"]{8,}['"]`
  - `cookie-parser`: `cookieParser\(['"][^'"]{8,}['"]\)`

## 6. Database, Message Broker & Generic Passwords

- **Database Connection URIs**:
  - `postgres(ql)?:\/\/[a-zA-Z0-9_]+:[^@\s]+@[a-zA-Z0-9_\.\-]+:[0-9]+\/[a-zA-Z0-9_]+`
  - `mongodb(\+srv)?:\/\/[a-zA-Z0-9_]+:[^@\s]+@[a-zA-Z0-9_\.\-]+`
  - `mysql:\/\/[a-zA-Z0-9_]+:[^@\s]+@[a-zA-Z0-9_\.\-]+:[0-9]+\/[a-zA-Z0-9_]+`
  - `redis:\/\/[^@\s]+@[a-zA-Z0-9_\.\-]+:[0-9]+`
  - `jdbc:(mysql|postgresql|oracle|sqlserver|db2):\/\/[^;]+;password=[^;]+`
- **Kafka & Broker SASL JAAS Configurations**:
  - `org\.apache\.kafka\.common\.security\.(plain|scram)\.PlainLoginModule\s+required\s+username=["'][^"']+["']\s+password=["'][^"']+["']`
- **Generic Password / Credential Properties**:
  - `(?i)(password|passwd|pwd|db_pass|db_password|admin_pass|root_password)\s*[:=]\s*["'][^"'\s]{6,}["']`
