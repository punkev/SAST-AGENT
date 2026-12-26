# Access, requests, paths and rendering

## 5. Broken Access Control & BOLA / IDOR (CWE-284, CWE-639, CWE-862)

- **Missing Endpoint Authorization**:
  - Java Spring: Endpoints lacking `@PreAuthorize("hasRole(...)")`, `@Secured`, or unprotected in `SecurityFilterChain`.
  - Node.js: Express/NestJS routes lacking auth guards / middleware on state-changing endpoints (`POST`, `PUT`, `DELETE`).
- **IDOR / Broken Object-Level Authorization (BOLA)**:
  - Endpoints receiving an ID parameter (`/api/documents/{id}`, `req.params.id`) and fetching/modifying the entity without asserting tenant/user ownership (`WHERE id = :id AND user_id = :currentUserId`).
- **URL Normalization & Filter Bypasses**:
  - Spring Security vs Interceptor inconsistencies: Matrix variable injection (`/admin;foo/users`), URL casing tricks on Windows, trailing slashes.
- **Mass Assignment (CWE-915)**:
  - Spring: `@RequestBody` or `@ModelAttribute` binding directly to JPA entity classes with sensitive fields (e.g., `role`, `isAdmin`, `balance`).
  - Node.js: `User.create(req.body)` or `User.update(req.body)` without strict schema filtering or DTOs.

## 6. Server-Side Request Forgery — SSRF (CWE-918)

- **Java**:
  - User-controlled URLs passed to `RestTemplate`, `WebClient`, `HttpURLConnection`, `HttpClient`, `URL.openStream()`, Apache `HttpClient`.
  - Bypasses of naive blacklists (handling `169.254.169.254`, `127.0.0.1`, `0.0.0.0`, `localhost`, `[::1]`, DNS rebinding).
- **Node.js**:
  - User-controlled URLs passed to `fetch`, `axios.get(req.body.url)`, `got()`, `request()`, `needle()`.

## 7. Path Traversal & Zip Slip (CWE-22, CWE-29)

- **Java**:
  - **Multipart File Upload Traversal**: Using `MultipartFile.getOriginalFilename()` directly without `new File(filename).getName()` or `Path.getFileName()`.
  - **Zip Slip**: Extracting entries from `ZipInputStream` using `entry.getName()` without asserting `destinationFile.getCanonicalPath().startsWith(targetDir.getCanonicalPath())`.
- **Node.js**:
  - `fs.readFile(path.join(__dirname, req.query.file))`, `res.sendFile(req.query.path)`.
  - Unsanitized archive extraction (`unzipper`, `tar`, `adm-zip`).

## 8. Cross-Site Scripting — XSS (CWE-79)

- **Java**:
  - Spring MVC controllers returning unescaped user data in Thymeleaf `th:utext` or JSP `<%= ... %>`.
- **Node.js**:
  - Frontend: `dangerouslySetInnerHTML`, `innerHTML`, `v-html`, `document.write()`.
  - Backend: `res.send("<h1>Hello " + req.query.name + "</h1>")`.
