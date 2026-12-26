# Key material and certificates

## 1. Cryptographic Keys & Symmetric Encryption Secrets

### Java Symmetric Encryption Keys & Specs
- **`SecretKeySpec` instantiations**:
  - `new SecretKeySpec\s*\(\s*["'][^"'\s]{8,}["']\.getBytes\(\)\s*,\s*["'](AES|DES|DESede|Blowfish|RC4|ChaCha20|HmacSHA256|HmacSHA512|HmacSHA1|HmacMD5)["']\s*\)`
  - `new SecretKeySpec\s*\(\s*new\s+byte\s*\[\s*\]\s*\{[^}]+\}\s*,\s*["'][A-Za-z0-9_-]+["']\s*\)`
  - `new SecretKeySpec\s*\(\s*(Base64\.getDecoder\(\)\.decode|Hex\.decodeHex|DatatypeConverter\.parseBase64Binary|Base64\.decodeBase64)\s*\(\s*["'][A-Za-z0-9+/=_-]{16,}["']\s*\)\s*,\s*["'][A-Za-z0-9_-]+["']\s*\)`
- **Key Derivation (PBE / PBKDF2 / Salt)**:
  - `new PBEKeySpec\s*\(\s*["'][^"'\s]{6,}["']\.toCharArray\(\)` or `new PBEKeySpec\s*\(\s*new\s+char\s*\[\s*\]\s*\{[^}]+\}`
  - Static Salts: `byte\s*\[\s*\]\s*(salt|SALT)\s*=\s*(new\s+byte\s*\[\s*\]\s*\{[^}]+\}|["'][^"'\s]{8,}["']\.getBytes\(\))`
- **Static Initialization Vectors (IVs) & Nonces**:
  - `new IvParameterSpec\s*\(\s*["'][^"'\s]{8,}["']\.getBytes\(\)\s*\)`
  - `new IvParameterSpec\s*\(\s*new\s+byte\s*\[\s*\]\s*\{[^}]+\}\s*\)`
  - `new GCMParameterSpec\s*\(\s*[0-9]+\s*,\s*["'][^"'\s]{8,}["']\.getBytes\(\)\s*\)`
- **Keystore & Truststore Passwords**:
  - `\.load\s*\(\s*[^,]+,\s*["'][^"'\s]{4,}["']\.toCharArray\(\)\s*\)`
  - Properties: `javax\.net\.ssl\.(keyStorePassword|trustStorePassword)\s*=\s*["']?[^"'\s]+["']?`
  - Spring: `server\.ssl\.(key-store-password|trust-store-password|key-password)\s*[:=]\s*["']?[^"'\s]+["']?`

### Node.js / JavaScript / TypeScript Symmetric Keys
- **Node `crypto` Module**:
  - `crypto\.createCipheriv\s*\(\s*['"][^'"]+['"]\s*,\s*(Buffer\.from\(['"][a-fA-F0-9+/=]{16,}['"]|['"][^'"]{16,32}['"])\s*,`
  - `crypto\.createDecipheriv\s*\(\s*['"][^'"]+['"]\s*,\s*(Buffer\.from\(['"][a-fA-F0-9+/=]{16,}['"]|['"][^'"]{16,32}['"])\s*,`
  - `crypto\.createHmac\s*\(\s*['"][a-zA-Z0-9_-]+['"]\s*,\s*['"][^'"]{8,}['"]\s*\)`
- **CryptoJS & Web Crypto API**:
  - `CryptoJS\.(AES|DES|TripleDES|RC4|Rabbit|Blowfish)\.(encrypt|decrypt)\s*\([^,]+,\s*['"][^'"]{8,}['"]`
  - `CryptoJS\.Hmac(SHA256|SHA512|SHA1|MD5)\s*\([^,]+,\s*['"][^'"]{8,}['"]`
  - `crypto\.subtle\.importKey\s*\(\s*['"]raw['"]\s*,\s*new\s+TextEncoder\(\)\.encode\(\s*['"][^'"]{8,}['"]\s*\)`

### Raw Hex & Base64 Key Assignments (Cross-Language)
- **Hex-encoded examples**:
  - `(?i)(aes_key|secret_key|crypto_key|encryption_key|symmetric_key|hmac_key|master_key|cipher_key)\s*[:=]\s*["']([0-9a-fA-F]{32}|[0-9a-fA-F]{48}|[0-9a-fA-F]{64}|[0-9a-fA-F]{128})["']`
- **Base64-encoded examples**:
  - `(?i)(aes_key|secret_key|crypto_key|encryption_key|symmetric_key|hmac_key|master_key|cipher_key)\s*[:=]\s*["']([A-Za-z0-9+/]{22}==|[A-Za-z0-9+/]{32}|[A-Za-z0-9+/]{43}=|[A-Za-z0-9+/]{86}==)["']`
- **Byte Array Initializer Literals**:
  - `(byte\s*\[\s*\]|Buffer\.from\(\[)\s*(0x[0-9a-fA-F]{1,2}\s*,\s*){7,}0x[0-9a-fA-F]{1,2}`

## 2. Asymmetric Private Keys & Certificates

- **PEM & OpenSSH Private Keys**:
  - `-----BEGIN (RSA |EC |DSA |OPENSSH |ENCRYPTED )?PRIVATE KEY-----`
  - `-----BEGIN PGP PRIVATE KEY BLOCK-----`
  - `-----BEGIN CERTIFICATE-----` (when paired with private key data)
- **PKCS#8 / PKCS#12 / DER Hex/Base64 Blobs**:
  - `KeyFactory\.getInstance\([^)]+\)\.generatePrivate\(new\s+PKCS8EncodedKeySpec\((Base64\.decode|Hex\.decode)\(["'][^"']+["']\)\)\)`
