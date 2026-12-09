<#
.SYNOPSIS
    Deterministic Pre-Scan Indexer for SAST-AGENT (Zero-LLM Pass 1 + Secret Heuristics).
.DESCRIPTION
    Dynamically loads .sast-agent/config/ignore-paths.yml, fingerprints ecosystems & web frameworks
    (Spring MVC/WebFlux, Apache Struts 1/2, JAX-RS, Servlets, Express, NestJS, Fastify, Koa, Hono,
    Next.js, Raw Node HTTP, Python, Go, .NET), runs single-line + multi-line compiled regex passes,
    evaluates secret signatures + Shannon entropy (masked output only), detects defense signals and
    ranked hotspot files, initializes RUN_DIR, and writes pre-scan-index.json + scan-progress.md.
.EXAMPLE
    .\scripts\pre-scan.cmd -Targets "C:\src\orders-api,C:\src\auth-service" -ScanType SAST
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string[]]$Targets = @(),

    [Parameter(Mandatory = $false)]
    [ValidateSet('SAST', 'Java', 'JS', 'SQL', 'Secrets')]
    [string]$ScanType = 'SAST',

    [Parameter(Mandatory = $false)]
    [string]$OutputRoot = '',

    [Parameter(Mandatory = $false)]
    [switch]$IncludeTests
)

$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir
if ([string]::IsNullOrWhiteSpace($OutputRoot)) {
    $OutputRoot = Join-Path $RepoRoot '.sast-agent\output'
}

if ($Targets.Count -eq 0) {
    $Targets = @($RepoRoot)
} else {
    $Targets = @($Targets | ForEach-Object { $_ -split ',' } | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
}

$ResolvedTargets = @()
foreach ($t in $Targets) {
    if (Test-Path -LiteralPath $t) {
        $ResolvedTargets += (Resolve-Path -LiteralPath $t).Path
    } else {
        Write-Warning "Target path not found, skipping: $t"
    }
}
if ($ResolvedTargets.Count -eq 0) {
    throw "No valid target folders provided."
}

# Build target_slug matching output-run-management.instructions.md
$TargetNameSet = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
$TargetNames = @()
foreach ($rt in $ResolvedTargets) {
    $slugSource = if (Test-Path -LiteralPath $rt -PathType Leaf) { Split-Path -Parent $rt } else { $rt }
    $base = Split-Path -Leaf $slugSource
    $clean = ($base -replace '[^A-Za-z0-9._-]', '-')
    if ([string]::IsNullOrWhiteSpace($clean)) { $clean = 'workspace' }
    if ($TargetNameSet.Add($clean)) { $TargetNames += $clean }
}
if ($TargetNames.Count -eq 1) {
    $TargetSlug = $TargetNames[0]
} elseif ($TargetNames.Count -eq 2) {
    $TargetSlug = "$($TargetNames[0])+$($TargetNames[1])"
} else {
    $extra = $TargetNames.Count - 2
    $TargetSlug = "$($TargetNames[0])+$($TargetNames[1])+$extra-more"
}

$PrefixMap = @{
    'SAST'    = 'SAST Run'
    'Java'    = 'Java SAST Run'
    'JS'      = 'JS SAST Run'
    'SQL'     = 'SQL Check Run'
    'Secrets' = 'Secrets Run'
}
$RunPrefix = $PrefixMap[$ScanType]

if (-not (Test-Path -LiteralPath $OutputRoot)) {
    New-Item -ItemType Directory -Path $OutputRoot -Force | Out-Null
}
$MaxN = 0
$ExistingDirs = Get-ChildItem -LiteralPath $OutputRoot -Directory -ErrorAction SilentlyContinue
foreach ($d in $ExistingDirs) {
    if ($d.Name -match "^$([regex]::Escape($RunPrefix))\s+(\d+)\b") {
        $num = [int]$Matches[1]
        if ($num -gt $MaxN) { $MaxN = $num }
    }
}
$NextN = $MaxN + 1
$RunDirName = "$RunPrefix $NextN - $TargetSlug"
$RunDir = Join-Path $OutputRoot $RunDirName
New-Item -ItemType Directory -Path $RunDir -Force | Out-Null

# ==============================================================================
# Dynamic Parsing of .sast-agent/config/ignore-paths.yml (Single Source of Truth)
# ==============================================================================
$IgnoreYmlPath = Join-Path $RepoRoot '.sast-agent\config\ignore-paths.yml'

$ExcludedDirNames = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
$TestDirNames     = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
$ExcludedExts     = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
$ExcludedFileSet  = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
$ExcludedFileRegexes  = New-Object System.Collections.Generic.List[regex]
$TestPathRegexes      = New-Object System.Collections.Generic.List[regex]
$WhitelistConfigRegexes = New-Object System.Collections.Generic.List[regex]

# Baseline defaults (merged with ignore-paths.yml)
foreach ($d in @('.git', '.svn', '.hg', '.idea', '.vscode', '.sast-agent', 'node_modules', 'target', 'build', 'dist', '.next', '.nuxt', '.output', '.turbo', '.cache', 'coverage', '.nyc_output', 'logs')) {
    [void]$ExcludedDirNames.Add($d)
}
foreach ($td in @('test', 'tests', 'tst', '__tests__', '__mocks__', 'mock', 'mocks', 'testdata', 'fixtures', 'sample', 'samples', 'demo', 'cypress', 'playwright', 'e2e')) {
    [void]$TestDirNames.Add($td)
}

function Convert-GlobToRegex {
    param([string]$Glob)
    $g = $Glob.Trim().Replace('\', '/')
    $escaped = [regex]::Escape($g)
    $escaped = $escaped.Replace('\*\*/', '(?:.+/)?').Replace('\*\*', '.*').Replace('\*', '[^/]*')
    return [regex]::new("^$escaped$", [System.Text.RegularExpressions.RegexOptions]::Compiled -bor [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
}

if (Test-Path -LiteralPath $IgnoreYmlPath) {
    $ymlLines = [System.IO.File]::ReadAllLines($IgnoreYmlPath)
    $section = 'none'
    $inTestSection = $false
    foreach ($yl in $ymlLines) {
        $trim = $yl.Trim()
        if ($trim -match '^#\s*6\.\s*Test Files') { $inTestSection = $true }
        elseif ($trim -match '^#\s*[78]\.') { $inTestSection = $false }

        if ($trim -match '^ignore\s*:') { $section = 'ignore'; continue }
        if ($trim -match '^whitelist_config_patterns\s*:') { $section = 'whitelist'; continue }
        if ($trim -match '^[a-zA-Z_]+\s*:' -and $trim -notmatch '^-') {
            if ($trim -notmatch '^exceptions:') { $section = 'other' }
            continue
        }
        if ([string]::IsNullOrWhiteSpace($trim) -or $trim.StartsWith('#')) { continue }

        if ($trim -match '^-\s*[''"]?([^''"#]+)[''"]?') {
            $pat = $Matches[1].Trim()
            if ($section -eq 'whitelist') {
                $WhitelistConfigRegexes.Add((Convert-GlobToRegex $pat))
            } elseif ($section -eq 'ignore') {
                if ($pat -match '^\*\*/\*(\.[A-Za-z0-9_]+)$') {
                    [void]$ExcludedExts.Add($Matches[1])
                } elseif ($pat -match '^\*\*/([^/*?]+)/\*\*$' -or $pat -match '^\*\*/([^/*?]+)/$') {
                    $dirName = $Matches[1]
                    if ($inTestSection) { [void]$TestDirNames.Add($dirName) }
                    else { [void]$ExcludedDirNames.Add($dirName) }
                } elseif ($pat -match '^\*\*/([^/*?]+)$' -and ($pat -notmatch '\*\.')) {
                    [void]$ExcludedFileSet.Add($Matches[1])
                } elseif ($pat -match '^\*\*/\*\.(min\.js|min\.css|bundle\.js)$') {
                    $ExcludedFileRegexes.Add((Convert-GlobToRegex $pat))
                } elseif ($inTestSection) {
                    $TestPathRegexes.Add((Convert-GlobToRegex $pat))
                } else {
                    $ExcludedFileRegexes.Add((Convert-GlobToRegex $pat))
                }
            }
        }
    }
}

$AllowedCodeExtensions = @(
    '.java', '.kt', '.kts', '.xml', '.properties', '.yml', '.yaml', '.jsp', '.jspx', '.html', '.htm', '.ftl',
    '.js', '.jsx', '.ts', '.tsx', '.mjs', '.cjs', '.ejs', '.pug', '.hbs', '.vue', '.svelte',
    '.py', '.go', '.cs', '.php', '.sql', '.pls', '.plsql', '.env', '.json', '.sh', '.ps1'
)

$ShouldScanTests = ($ScanType -eq 'Secrets') -or $IncludeTests.IsPresent

function Test-IsTestFile {
    param([string]$FullPath)
    $norm = $FullPath.Replace('\', '/')
    if ($norm -match '/src/(test|it)/') { return $true }
    if ($norm -match '/(test|tests|tst|__tests__|__mocks__|mock|mocks|testdata|fixtures|sample|samples|demo|cypress|playwright|e2e)/') { return $true }
    foreach ($tr in $script:TestPathRegexes) {
        if ($tr.IsMatch($norm)) { return $true }
    }
    $name = [System.IO.Path]::GetFileName($FullPath)
    if ($name -match '(Test|Tests|TestCase|IT)\.java$' -or $name -match '^(Test|IT).*\.java$') { return $true }
    if ($name -match '\.(test|spec|mock)\.(js|jsx|ts|tsx|mjs|cjs)$') { return $true }
    return $false
}

function Test-IsSecurityConfig {
    param([string]$FullPath)
    $norm = $FullPath.Replace('\', '/')
    foreach ($wr in $script:WhitelistConfigRegexes) {
        if ($wr.IsMatch($norm)) { return $true }
    }
    $name = [System.IO.Path]::GetFileName($FullPath)
    if ($name -match '^(application|bootstrap).*\.(yml|yaml|properties)$') { return $true }
    if ($name -match '^(SecurityConfig|WebSecurityConfig.*)\.java$') { return $true }
    if ($name -match '^struts(-config)?(-.*)?\.xml$' -or $name -eq 'struts.properties') { return $true }
    if ($name -in @('pom.xml', 'build.gradle', 'build.gradle.kts', 'package.json', 'tsconfig.json', 'web.xml', 'mybatis-config.xml', 'validation.xml', 'nest-cli.json')) { return $true }
    if ($name -match '^(next|nuxt)\.config\.(js|mjs|ts)$') { return $true }
    if ($name -like '.env*') { return $true }
    return $false
}

$FilesToScan = New-Object System.Collections.Generic.List[string]
$SeenFilesToScan = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
$FilesIgnoredCount = 0

function Add-ScannableFile {
    param([System.IO.FileInfo]$FileInfo)
    if ($null -eq $FileInfo -or -not $FileInfo.Exists) { return }
    $fname = $FileInfo.Name
    $ext = $FileInfo.Extension.ToLowerInvariant()
    $norm = $FileInfo.FullName.Replace('\', '/')

    if ($ExcludedFileSet.Contains($fname) -or $ExcludedExts.Contains($ext)) {
        $script:FilesIgnoredCount++
        return
    }
    $matchedExcl = $false
    foreach ($er in $ExcludedFileRegexes) {
        if ($er.IsMatch($norm)) { $matchedExcl = $true; break }
    }
    if ($matchedExcl -or ($fname -match '\.(min\.js|min\.css|bundle\.js)$')) {
        $script:FilesIgnoredCount++
        return
    }
    if ((-not $ShouldScanTests) -and (Test-IsTestFile -FullPath $FileInfo.FullName)) {
        $script:FilesIgnoredCount++
        return
    }
    $isConfig = Test-IsSecurityConfig -FullPath $FileInfo.FullName
    if (($AllowedCodeExtensions -contains $ext) -or $isConfig -or ($fname -like '.env*')) {
        if ($FileInfo.Length -le 1048576) {
            if ($SeenFilesToScan.Add($FileInfo.FullName)) {
                $FilesToScan.Add($FileInfo.FullName)
            }
        } else {
            $script:FilesIgnoredCount++
        }
    }
}

function Collect-SourceFiles {
    param([string]$DirPath)
    $dirInfo = New-Object System.IO.DirectoryInfo($DirPath)
    if (-not $dirInfo.Exists) { return }

    foreach ($sub in $dirInfo.GetDirectories()) {
        $subName = $sub.Name
        if ($ExcludedDirNames.Contains($subName)) {
            $script:FilesIgnoredCount++
            continue
        }
        if (-not $ShouldScanTests) {
            if ($TestDirNames.Contains($subName)) {
                $script:FilesIgnoredCount++
                continue
            }
            $normSub = $sub.FullName.Replace('\', '/')
            if ($normSub -match '/src/(test|it)$') {
                $script:FilesIgnoredCount++
                continue
            }
        }
        Collect-SourceFiles -DirPath $sub.FullName
    }

    foreach ($f in $dirInfo.GetFiles()) {
        Add-ScannableFile -FileInfo $f
    }
}

foreach ($rt in $ResolvedTargets) {
    if (Test-Path -LiteralPath $rt -PathType Leaf) {
        Add-ScannableFile -FileInfo (Get-Item -LiteralPath $rt)
    } else {
        Collect-SourceFiles -DirPath $rt
    }
}

# ==============================================================================
# Helper Functions: Snippets, Line Offsets, Shannon Entropy & Secret Masking
# ==============================================================================
$FrameworkSet = New-Object System.Collections.Generic.HashSet[string]
function Add-Framework { param([string]$Name) [void]$script:FrameworkSet.Add($Name) }

function Format-Snippet {
    param([string]$LineText)
    $trimmed = $LineText.Trim()
    if ($trimmed.Length -gt 140) { return ($trimmed.Substring(0, 140) + '...') }
    return $trimmed
}

function Compile-PatternList {
    param([array]$Items)
    foreach ($item in $Items) {
        $opts = [System.Text.RegularExpressions.RegexOptions]::Compiled
        if ($item.Multiline) { $opts = $opts -bor [System.Text.RegularExpressions.RegexOptions]::Singleline }
        $item.Compiled = [regex]::new($item.Regex, $opts)
    }
    return $Items
}

function Get-LineStarts {
    param([string]$Text)
    $starts = New-Object System.Collections.Generic.List[int]
    $starts.Add(0)
    for ($idx = 0; $idx -lt $Text.Length; $idx++) {
        if ($Text[$idx] -eq "`n") {
            $starts.Add($idx + 1)
        }
    }
    return $starts.ToArray()
}

function Get-LineNumberFromOffset {
    param([int[]]$LineStarts, [int]$Offset)
    $pos = [System.Array]::BinarySearch($LineStarts, $Offset)
    if ($pos -ge 0) { return ($pos + 1) }
    return ([math]::Abs($pos) - 1)
}

function Get-ShannonEntropy {
    param([string]$Text)
    if ([string]::IsNullOrEmpty($Text)) { return 0.0 }
    $counts = @{}
    foreach ($ch in $Text.ToCharArray()) {
        if ($counts.ContainsKey($ch)) { $counts[$ch]++ } else { $counts[$ch] = 1 }
    }
    $len = [double]$Text.Length
    $entropy = 0.0
    foreach ($k in $counts.Keys) {
        $p = [double]$counts[$k] / $len
        $entropy -= $p * [Math]::Log($p, 2.0)
    }
    return [Math]::Round($entropy, 2)
}

function Get-MaskedSecretPreview {
    param([string]$Raw)
    if ([string]::IsNullOrEmpty($Raw) -or $Raw.Length -lt 12) { return '[MASKED]' }
    return "$($Raw.Substring(0, 4))...$($Raw.Substring($Raw.Length - 4))"
}

# ==============================================================================
# Pattern Tables (Endpoints, Multi-Line Routes/Sinks, Secrets, Defenses)
# ==============================================================================
$JavaEntryPatterns = Compile-PatternList @(
    @{ Kind = 'Spring MVC';             Framework = 'Spring MVC';      Regex = '@(RestController|Controller|RequestMapping|GetMapping|PostMapping|PutMapping|DeleteMapping|PatchMapping)\b' },
    @{ Kind = 'Spring WebFlux';         Framework = 'Spring WebFlux';  Regex = 'RouterFunctions\.route\(|RouterFunction<|HandlerFunction<' },
    @{ Kind = 'Spring / Java GraphQL';  Framework = 'Java GraphQL';    Regex = '@(QueryMapping|MutationMapping|SubscriptionMapping|SchemaMapping|GraphQLApi)\b' },
    @{ Kind = 'Java gRPC Service';      Framework = 'Java gRPC';       Regex = '@GrpcService\b|\bextends\s+\w+ImplBase\b' },
    @{ Kind = 'Struts 2 Action';        Framework = 'Apache Struts 2'; Regex = '\bextends\s+ActionSupport\b|\bimplements\s+Action\b|@(Action|Actions|Namespace|ParentPackage|Result|Results)\b|org\.apache\.struts2\.|\bpublic\s+class\s+\w+Action\b' },
    @{ Kind = 'Struts 1 Action';        Framework = 'Apache Struts 1'; Regex = '\bextends\s+(Action|DispatchAction|LookupDispatchAction|MappingDispatchAction|ActionForm|ValidatorForm)\b|execute\s*\(\s*ActionMapping\b|org\.apache\.struts\.action\.' },
    @{ Kind = 'JAX-RS Endpoint';        Framework = 'JAX-RS';          Regex = '@(Path|ApplicationPath)\s*\(|@(GET|POST|PUT|DELETE|PATCH)\b' },
    @{ Kind = 'Java Servlet / Filter';  Framework = 'Java Servlets';   Regex = '@(WebServlet|WebFilter|ServerEndpoint)\b|\bextends\s+HttpServlet\b|\b(doGet|doPost|doPut|doDelete|doHead|doOptions)\s*\(\s*HttpServletRequest|\bextends\s+OncePerRequestFilter\b|\bimplements\s+(WebFilter|HandlerInterceptor)\b|SecurityFilterChain' },
    @{ Kind = 'Java Queue / Scheduler'; Framework = '';                Regex = '@(KafkaListener|RabbitListener|JmsListener|SqsListener|Scheduled)\b' }
)

$JavaXmlEntryPatterns = Compile-PatternList @(
    @{ Kind = 'Struts 2 XML Action'; Framework = 'Apache Struts 2'; Regex = '<action\s+[^>]*\bname\s*=|<package\s+[^>]*\bnamespace\s*=' },
    @{ Kind = 'Struts 1 XML Action'; Framework = 'Apache Struts 1'; Regex = '<action\s+[^>]*\bpath\s*=|<form-bean\s+' },
    @{ Kind = 'Servlet web.xml';     Framework = 'Java Servlets';   Regex = '<(servlet-mapping|filter-mapping|url-pattern)>' }
)

$JsEntryPatterns = Compile-PatternList @(
    @{ Kind = 'Express / Router / Koa / Hono'; Framework = 'Express / Node Router'; Regex = '\b(app|router|server|api|v1|v2|fastify|koaRouter|hono)\.(get|post|put|delete|patch|all|options|head|use|route)\s*\(|express\.Router\s*\(|fastify\.route\s*\(' },
    @{ Kind = 'Raw Node HTTP Server';          Framework = 'Node.js HTTP';          Regex = '\b(http|https|http2)\.createServer\s*\(' },
    @{ Kind = 'NestJS Controller / Route';     Framework = 'NestJS';                Regex = '@(Controller|Get|Post|Put|Delete|Patch|All|Options|Head|MessagePattern|EventPattern)\s*\(' },
    @{ Kind = 'Node GraphQL / tRPC Resolver';  Framework = 'Node GraphQL / tRPC';   Regex = '@(Resolver|Query|Mutation|Subscription)\s*\(|createTRPCRouter\s*\(|publicProcedure\.|protectedProcedure\.' },
    @{ Kind = 'Next.js Route / Server Action'; Framework = 'Next.js';               Regex = 'export\s+(async\s+)?function\s+(GET|POST|PUT|DELETE|PATCH|HEAD|OPTIONS)\b|[''"]use server[''"]' },
    @{ Kind = 'Node Queue / WebSocket';        Framework = '';                      Regex = 'new\s+Worker\s*\(|consumer\.run\s*\(|channel\.consume\s*\(|\.(on|once)\s*\(\s*[''"]connection[''"]' }
)

$OtherEntryPatterns = Compile-PatternList @(
    @{ Kind = 'Python Route';     Ext = @('.py'); Framework = 'Python Web'; Regex = '@(app|router|bp|blueprint)\.(route|get|post|put|delete|patch)\s*\(|path\s*\(\s*[''"]' },
    @{ Kind = 'Go HTTP Route';    Ext = @('.go'); Framework = 'Go HTTP';    Regex = 'http\.HandleFunc\s*\(|\.(GET|POST|PUT|DELETE|PATCH|HandleFunc)\s*\(' },
    @{ Kind = 'ASP.NET Endpoint'; Ext = @('.cs'); Framework = 'ASP.NET';    Regex = '\[(HttpGet|HttpPost|HttpPut|HttpDelete|HttpPatch|ApiController|Route)\b' }
)

# Multi-line patterns for wrapped annotations, chained routes, XML actions, and concatenated SQL
$MultiLineEntryPatterns = Compile-PatternList @(
    @{ Lang = 'JVM'; Kind = 'Multi-line Spring Mapping'; Framework = 'Spring MVC';     Multiline = $true; Regex = '@(?:Request|Get|Post|Put|Delete|Patch)Mapping\s*\([^)]{1,240}?\)' },
    @{ Lang = 'XML'; Kind = 'Multi-line Struts Action';  Framework = 'Apache Struts 2'; Multiline = $true; Regex = '<action\b[^>]{1,300}?\bname\s*=\s*[''"][^''"]+[''"]' },
    @{ Lang = 'XML'; Kind = 'Multi-line Struts 1 Action';Framework = 'Apache Struts 1'; Multiline = $true; Regex = '<action\b[^>]{1,300}?\bpath\s*=\s*[''"][^''"]+[''"]' },
    @{ Lang = 'JS';  Kind = 'Multi-line Node Route';     Framework = 'Express / Node Router'; Multiline = $true; Regex = '\b(?:app|router|server|fastify)\s*\r?\n?\s*\.(?:route|get|post|put|delete|patch|use)\s*\(' }
)

$MultiLineSinkPatterns = Compile-PatternList @(
    @{ Category = 'SQL / ORM / MyBatis'; Multiline = $true; Regex = '(?:createNativeQuery|createQuery|JdbcTemplate\.[a-zA-Z]+|Statement\.execute[a-zA-Z]*)\s*\([^;]{1,350}?\+' },
    @{ Category = 'SQL / ORM / MyBatis'; Multiline = $true; Regex = '(?:\$queryRawUnsafe|sequelize\.literal|knex\.raw)\s*\([^;]{1,350}?(?:\+|\$\{)' }
)

$SinkPatterns = Compile-PatternList @(
    @{ Category = 'SQL / ORM / MyBatis';   Regex = 'createNativeQuery\s*\(|createQuery\s*\(|JdbcTemplate\.|Statement\.execute|\$\{[A-Za-z0-9_.]+\}|\$queryRawUnsafe|sequelize\.literal|knex\.raw|EXECUTE\s+IMMEDIATE|sp_executesql' },
    @{ Category = 'Struts / OGNL / Bean';  Regex = 'Ognl\.(getValue|setValue)|ActionContext\.getContext|ValueStack|TextParseUtil\.translateVariables|BeanUtils\.(populate|copyProperties)|<s:(property|text|url|a)[^>]*escape\s*=\s*["'']false["'']' },
    @{ Category = 'Command / Code / JNDI'; Regex = 'Runtime\.getRuntime\(\)\.exec|new\s+ProcessBuilder|InitialContext\.lookup|SpelExpressionParser|child_process\.(exec|execSync|spawn)|eval\s*\(|new\s+Function\(|vm\.runInNewContext' },
    @{ Category = 'Deserialization / XXE'; Regex = 'ObjectInputStream|XMLDecoder|enableDefaultTyping|activateDefaultTyping|Id\.(CLASS|MINIMAL_CLASS)|new\s+Yaml\s*\(\)|DocumentBuilderFactory|SAXParserFactory|node-serialize' },
    @{ Category = 'SSTI';                  Regex = 'th:utext|ejs\.render\s*\(|pug\.compile\s*\(|Handlebars\.compile\s*\(' },
    @{ Category = 'SSRF';                  Regex = 'new\s+RestTemplate|WebClient\.|HttpURLConnection|openStream\s*\(|axios\.(get|post|request)\(|fetch\s*\(' },
    @{ Category = 'Path / Zip Traversal';  Regex = 'getOriginalFilename\s*\(|ZipInputStream|res\.sendFile\s*\(|fs\.(readFile|createReadStream)\s*\(' },
    @{ Category = 'Prototype Pollution';   Regex = '_\.(merge|defaultsDeep)\s*\(|__proto__|constructor\.prototype' },
    @{ Category = 'Crypto / Weak PRNG';    Regex = 'Cipher\.getInstance\s*\(\s*["'']AES["'']\s*\)|new\s+Random\s*\(|ThreadLocalRandom|Math\.random\s*\(' },
    @{ Category = 'TLS / Redirect / XSS';  Regex = 'NoopHostnameVerifier|X509TrustManager|NODE_TLS_REJECT_UNAUTHORIZED|rejectUnauthorized\s*:\s*false|dangerouslySetInnerHTML|sendRedirect\s*\(|res\.redirect\s*\(' }
)

# Full secret signature set synced with .github/instructions/secret-detection.instructions.md
$SecretPatterns = Compile-PatternList @(
    @{ Category = 'Symmetric Key / IV / Keystore'; Regex = 'new\s+SecretKeySpec\s*\(|new\s+PBEKeySpec\s*\(|new\s+(?:Iv|GCM)ParameterSpec\s*\(|crypto\.create(?:Ci|Deci)pheriv\s*\(|crypto\.createHmac\s*\(|CryptoJS\.(?:AES|DES|TripleDES|RC4|Hmac)|crypto\.subtle\.importKey|server\.ssl\.(?:key-store-password|trust-store-password|key-password)|javax\.net\.ssl\.(?:keyStorePassword|trustStorePassword)|(?:byte\s*\[\s*\]|Buffer\.from\(\[)\s*(?:0x[0-9a-fA-F]{1,2}\s*,\s*){7,}' },
    @{ Category = 'Private Key / PKCS8';           Regex = '-----BEGIN\s+(?:RSA |EC |DSA |OPENSSH |ENCRYPTED |PGP )?PRIVATE KEY-----|PKCS8EncodedKeySpec' },
    @{ Category = 'Cloud / Infra Token';           Regex = '(?:AKIA|ASIA|AROA|AIDA)[0-9A-Z]{16}|(?i)aws_secret_access_key\s*[:=]\s*["''][0-9a-zA-Z/+]{40}["'']|AIza[0-9A-Za-z\-_]{35}|"private_key_id"\s*:\s*"[0-9a-f]{40}"|(?i)k8s_token\s*[:=]\s*["'']eyJh' },
    @{ Category = 'API / SaaS / Webhook Token';    Regex = 'ghp_[0-9A-Za-z]{36}|github_pat_[0-9A-Za-z_]{40,}|gho_[0-9A-Za-z]{36}|glpat-[0-9A-Za-z\-_]{20,}|xox[bp]-[0-9]{10,13}-[0-9]{10,13}-[A-Za-z0-9]{20,}|https://hooks\.slack\.com/services/|sk_live_[0-9A-Za-z]{20,}|rk_live_[0-9A-Za-z]{20,}|whsec_[0-9A-Za-z]{24,}|shpss_[0-9a-fA-F]{32}|SG\.[A-Za-z0-9_\-\.]{20,}|sk-proj-[A-Za-z0-9_\-]{40,}|sk-[A-Za-z0-9]{48}|(?i)(?:slack_signing_secret|github_webhook|razorpay_secret)\s*[:=]\s*["''][^"''\s]{12,}["'']' },
    @{ Category = 'JWT / Session / Basic Auth';    Regex = 'Jwts\.parser\(\)\.setSigningKey\s*\(\s*["''][^"''\s]{8,}["'']|jwt\.(?:sign|verify)\s*\([^,]+,\s*[''"][^''"]{8,}[''"]|eyJh[A-Za-z0-9_-]{8,}\.eyJh[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]+|Basic\s+[A-Za-z0-9+/=]{16,}|cookieParser\s*\(\s*[''"][^''"]{8,}[''"]|express-session[^\n]*secret\s*:\s*[''"][^''"]{8,}[''"]' },
    @{ Category = 'DB URI / JAAS / Password';      Regex = '(?:jdbc:(?:mysql|postgresql|oracle|sqlserver|db2):[^\s"'']*password=|postgres(?:ql)?://[^:\s]+:[^@\s]+@|mongodb(?:\+srv)?://[^:\s]+:[^@\s]+@|mysql://[^:\s]+:[^@\s]+@|redis://[^@\s]+@|PlainLoginModule\s+required[^\n]*password=)|(?i)(?:db_pass|db_password|admin_pass|root_password|password|passwd|pwd)\s*[:=]\s*["''][^"''\s]{6,}["'']' }
)

$EntropyAssignRegex = [regex]::new('(?i)(aes_key|secret_key|crypto_key|encryption_key|symmetric_key|hmac_key|master_key|cipher_key|api_key|apikey|secret|token|auth|salt|iv|key)\s*[:=]\s*["'']([^"''\s]{16,})["'']', [System.Text.RegularExpressions.RegexOptions]::Compiled)
$PlaceholderRegex   = [regex]::new('(?i)^(password|123456|admin|your_api_key|insert_.*|change_me|xxxx+|test_token.*|dummy.*|placeholder.*|example.*)$', [System.Text.RegularExpressions.RegexOptions]::Compiled)
$HexOnlyRegex       = [regex]::new('^[0-9a-fA-F]+$', [System.Text.RegularExpressions.RegexOptions]::Compiled)
$NextPagesRegex     = [regex]::new('export\s+default\s+|module\.exports\s*=', [System.Text.RegularExpressions.RegexOptions]::Compiled)
$HandlerFileRegex   = [regex]::new('(?i)(Controller|Router|Routes?|Action|Handler|Endpoint|Resolver|Resource|Servlet|Filter|Middleware|Guard)\.(java|kt|kts|js|jsx|ts|tsx|mjs|cjs|py|go|cs|php)$', [System.Text.RegularExpressions.RegexOptions]::Compiled)
$HandlerDirRegex    = [regex]::new('(?i)/(controllers|routes|routers|actions|handlers|endpoints|resolvers|api)/', [System.Text.RegularExpressions.RegexOptions]::Compiled)

$DefensePatterns = Compile-PatternList @(
    @{ Type = 'AuthGuard';        Regex = '@(?:PreAuthorize|Secured|RolesAllowed)\b|SecurityFilterChain|passport\.authenticate' },
    @{ Type = 'ParamQuery';       Regex = 'PreparedStatement|NamedParameterJdbcTemplate|#\{[A-Za-z0-9_.]+\}|\$queryRaw`|setParameter\s*\(' },
    @{ Type = 'InputValidation';  Regex = '@Valid\b|ValidationPipe|zod\.|z\.object|Joi\.object|class-validator' },
    @{ Type = 'SecureCrypto';     Regex = 'SecureRandom|crypto\.randomBytes|crypto\.randomInt|AES/GCM/NoPadding|helmet\s*\(' }
)

# ==============================================================================
# Scan Execution
# ==============================================================================
$HasJava = $false; $HasNode = $false; $HasPython = $false; $HasGo = $false; $HasDotNet = $false

$SecurityConfigs    = New-Object System.Collections.Generic.List[object]
$EntryPoints        = New-Object System.Collections.Generic.List[object]
$Sinks              = New-Object System.Collections.Generic.List[object]
$SecretHitLocations = New-Object System.Collections.Generic.List[object]

$SeenEntries = New-Object System.Collections.Generic.HashSet[string]
$SeenSinks   = New-Object System.Collections.Generic.HashSet[string]
$SeenSecrets = New-Object System.Collections.Generic.HashSet[string]

$FileStats = @{}
$DefenseCounts = @{ AuthGuard = 0; ParamQuery = 0; InputValidation = 0; SecureCrypto = 0 }

function Ensure-FileStat {
    param([string]$File)
    if (-not $script:FileStats.ContainsKey($File)) {
        $script:FileStats[$File] = @{ entryPoints = 0; sinks = 0; defenses = (New-Object System.Collections.Generic.HashSet[string]) }
    }
}

foreach ($filePath in $FilesToScan) {
    $ext = [System.IO.Path]::GetExtension($filePath).ToLowerInvariant()
    $fname = [System.IO.Path]::GetFileName($filePath)
    $normPath = $filePath.Replace('\', '/')

    $isJvmFile = $ext -in @('.java', '.kt', '.kts')
    $isXmlFile = $ext -eq '.xml'
    $isJsFile  = $ext -in @('.js', '.jsx', '.ts', '.tsx', '.mjs', '.cjs')

    if ($isJvmFile -or $fname -in @('pom.xml', 'build.gradle', 'build.gradle.kts', 'struts.xml', 'struts-config.xml', 'web.xml')) { $HasJava = $true }
    if ($isJsFile -or $fname -eq 'package.json') { $HasNode = $true }
    if ($ext -eq '.py') { $HasPython = $true }
    if ($ext -eq '.go') { $HasGo = $true }
    if ($ext -eq '.cs') { $HasDotNet = $true }

    if (Test-IsSecurityConfig -FullPath $filePath) {
        $SecurityConfigs.Add([PSCustomObject]@{ file = $filePath; name = $fname })
    }

    $rawText = $null
    try { $rawText = [System.IO.File]::ReadAllText($filePath) } catch { continue }

    # Manifest-level framework fingerprinting
    if ($fname -in @('pom.xml', 'build.gradle', 'build.gradle.kts')) {
        if ($rawText -match 'spring-boot') { Add-Framework 'Spring Boot' }
        if ($rawText -match 'spring-webmvc|spring-web\b') { Add-Framework 'Spring MVC' }
        if ($rawText -match 'spring-webflux') { Add-Framework 'Spring WebFlux' }
        if ($rawText -match 'struts2-core|org\.apache\.struts.*2\.|struts2-') { Add-Framework 'Apache Struts 2' }
        elseif ($rawText -match 'struts-core|struts-taglib|org\.apache\.struts') { Add-Framework 'Apache Struts 1' }
    } elseif ($fname -match '^struts(-.*)?\.xml$') {
        Add-Framework 'Apache Struts 2'
    } elseif ($fname -match '^struts-config(-.*)?\.xml$') {
        Add-Framework 'Apache Struts 1'
    } elseif ($fname -eq 'package.json') {
        if ($rawText -match '"express"\s*:') { Add-Framework 'Express.js' }
        if ($rawText -match '"@nestjs/') { Add-Framework 'NestJS' }
        if ($rawText -match '"fastify"\s*:') { Add-Framework 'Fastify' }
        if ($rawText -match '"koa"\s*:') { Add-Framework 'Koa' }
        if ($rawText -match '"hono"\s*:') { Add-Framework 'Hono' }
        if ($rawText -match '"next"\s*:') { Add-Framework 'Next.js' }
    }

    $lineStarts = Get-LineStarts $rawText
    $lines = $rawText -split "`r?`n"
    $isNextPagesApi = $isJsFile -and ($normPath -match '/pages/api/')
    $isTest = Test-IsTestFile -FullPath $filePath

    # Defense signal detection per file
    if ($ScanType -ne 'Secrets') {
        foreach ($dp in $DefensePatterns) {
            if ($dp.Compiled.IsMatch($rawText)) {
                Ensure-FileStat $filePath
                if ($FileStats[$filePath].defenses.Add($dp.Type)) {
                    $DefenseCounts[$dp.Type]++
                }
            }
        }
    }

    # Single-line scans
    for ($i = 0; $i -lt $lines.Length; $i++) {
        $lineText = $lines[$i]
        $lineNum = $i + 1
        if ([string]::IsNullOrWhiteSpace($lineText)) { continue }

        if ($ScanType -ne 'Secrets') {
            $matchedEntry = $false
            if ($isJvmFile) {
                foreach ($ep in $JavaEntryPatterns) {
                    if ($ep.Compiled.IsMatch($lineText)) {
                        if (-not [string]::IsNullOrEmpty($ep.Framework)) { Add-Framework $ep.Framework }
                        $key = "$filePath|$lineNum|$($ep.Kind)"
                        if ($SeenEntries.Add($key)) {
                            $EntryPoints.Add([PSCustomObject]@{ file = $filePath; line = $lineNum; kind = $ep.Kind; snippet = (Format-Snippet $lineText) })
                            Ensure-FileStat $filePath; $FileStats[$filePath].entryPoints++
                        }
                        $matchedEntry = $true; break
                    }
                }
            } elseif ($isXmlFile) {
                foreach ($ep in $JavaXmlEntryPatterns) {
                    if ($ep.Compiled.IsMatch($lineText)) {
                        if (-not [string]::IsNullOrEmpty($ep.Framework)) { Add-Framework $ep.Framework }
                        $key = "$filePath|$lineNum|$($ep.Kind)"
                        if ($SeenEntries.Add($key)) {
                            $EntryPoints.Add([PSCustomObject]@{ file = $filePath; line = $lineNum; kind = $ep.Kind; snippet = (Format-Snippet $lineText) })
                            Ensure-FileStat $filePath; $FileStats[$filePath].entryPoints++
                        }
                        $matchedEntry = $true; break
                    }
                }
            } elseif ($isJsFile) {
                foreach ($ep in $JsEntryPatterns) {
                    if ($ep.Compiled.IsMatch($lineText)) {
                        if (-not [string]::IsNullOrEmpty($ep.Framework)) { Add-Framework $ep.Framework }
                        $key = "$filePath|$lineNum|$($ep.Kind)"
                        if ($SeenEntries.Add($key)) {
                            $EntryPoints.Add([PSCustomObject]@{ file = $filePath; line = $lineNum; kind = $ep.Kind; snippet = (Format-Snippet $lineText) })
                            Ensure-FileStat $filePath; $FileStats[$filePath].entryPoints++
                        }
                        $matchedEntry = $true; break
                    }
                }
                if ((-not $matchedEntry) -and $isNextPagesApi -and ($NextPagesRegex.IsMatch($lineText))) {
                    Add-Framework 'Next.js'
                    $key = "$filePath|$lineNum|Next.js Pages API Handler"
                    if ($SeenEntries.Add($key)) {
                        $EntryPoints.Add([PSCustomObject]@{ file = $filePath; line = $lineNum; kind = 'Next.js Pages API Handler'; snippet = (Format-Snippet $lineText) })
                        Ensure-FileStat $filePath; $FileStats[$filePath].entryPoints++
                    }
                }
            } else {
                foreach ($ep in $OtherEntryPatterns) {
                    if (($ep.Ext -contains $ext) -and ($ep.Compiled.IsMatch($lineText))) {
                        if (-not [string]::IsNullOrEmpty($ep.Framework)) { Add-Framework $ep.Framework }
                        $key = "$filePath|$lineNum|$($ep.Kind)"
                        if ($SeenEntries.Add($key)) {
                            $EntryPoints.Add([PSCustomObject]@{ file = $filePath; line = $lineNum; kind = $ep.Kind; snippet = (Format-Snippet $lineText) })
                            Ensure-FileStat $filePath; $FileStats[$filePath].entryPoints++
                        }
                        break
                    }
                }
            }

            foreach ($sp in $SinkPatterns) {
                if (($ScanType -eq 'SQL') -and ($sp.Category -ne 'SQL / ORM / MyBatis')) { continue }
                if ($sp.Compiled.IsMatch($lineText)) {
                    $key = "$filePath|$lineNum|$($sp.Category)"
                    if ($SeenSinks.Add($key)) {
                        $Sinks.Add([PSCustomObject]@{ file = $filePath; line = $lineNum; category = $sp.Category; snippet = (Format-Snippet $lineText) })
                        Ensure-FileStat $filePath; $FileStats[$filePath].sinks++
                    }
                }
            }
        }

        if ($ScanType -in @('SAST', 'Secrets')) {
            $secMatched = $false
            foreach ($sec in $SecretPatterns) {
                $m = $sec.Compiled.Match($lineText)
                if ($m.Success) {
                    $key = "$filePath|$lineNum|$($sec.Category)"
                    if ($SeenSecrets.Add($key)) {
                        $SecretHitLocations.Add([PSCustomObject]@{
                            file          = $filePath
                            line          = $lineNum
                            category      = $sec.Category
                            entropy       = (Get-ShannonEntropy $m.Value)
                            maskedPreview = (Get-MaskedSecretPreview $m.Value)
                            isTest        = $isTest
                        })
                    }
                    $secMatched = $true; break
                }
            }
            if (-not $secMatched) {
                $em = $EntropyAssignRegex.Match($lineText)
                if ($em.Success) {
                    $val = $em.Groups[2].Value
                    if (-not $PlaceholderRegex.IsMatch($val)) {
                        $ent = Get-ShannonEntropy $val
                        $isHex = $HexOnlyRegex.IsMatch($val)
                        if (($isHex -and $ent -ge 3.0) -or (-not $isHex -and $ent -ge 3.5)) {
                            $key = "$filePath|$lineNum|High-Entropy Secret Assignment"
                            if ($SeenSecrets.Add($key)) {
                                $SecretHitLocations.Add([PSCustomObject]@{
                                    file          = $filePath
                                    line          = $lineNum
                                    category      = 'High-Entropy Secret Assignment'
                                    entropy       = $ent
                                    maskedPreview = (Get-MaskedSecretPreview $val)
                                    isTest        = $isTest
                                })
                            }
                        }
                    }
                }
            }
        }
    }

    # Multi-line pass (wrapped annotations, chained Express routes, multi-line SQL concatenation)
    if ($ScanType -ne 'Secrets') {
        foreach ($mep in $MultiLineEntryPatterns) {
            if (($mep.Lang -eq 'JVM' -and -not $isJvmFile) -or ($mep.Lang -eq 'XML' -and -not $isXmlFile) -or ($mep.Lang -eq 'JS' -and -not $isJsFile)) { continue }
            foreach ($m in $mep.Compiled.Matches($rawText)) {
                $ln = Get-LineNumberFromOffset $lineStarts $m.Index
                if (-not [string]::IsNullOrEmpty($mep.Framework)) { Add-Framework $mep.Framework }
                # Only add if no entry point was already recorded at this exact line
                $alreadyLine = $false
                foreach ($epExisting in $EntryPoints) {
                    if ($epExisting.file -eq $filePath -and $epExisting.line -eq $ln) { $alreadyLine = $true; break }
                }
                if (-not $alreadyLine) {
                    $key = "$filePath|$ln|$($mep.Kind)"
                    if ($SeenEntries.Add($key)) {
                        $flat = ($m.Value -replace '\s+', ' ')
                        $EntryPoints.Add([PSCustomObject]@{ file = $filePath; line = $ln; kind = $mep.Kind; snippet = (Format-Snippet $flat) })
                        Ensure-FileStat $filePath; $FileStats[$filePath].entryPoints++
                    }
                }
            }
        }
        foreach ($msp in $MultiLineSinkPatterns) {
            foreach ($m in $msp.Compiled.Matches($rawText)) {
                $ln = Get-LineNumberFromOffset $lineStarts $m.Index
                $key = "$filePath|$ln|$($msp.Category)"
                if ($SeenSinks.Add($key)) {
                    $flat = ($m.Value -replace '\s+', ' ')
                    $Sinks.Add([PSCustomObject]@{ file = $filePath; line = $ln; category = $msp.Category; snippet = (Format-Snippet $flat) })
                    Ensure-FileStat $filePath; $FileStats[$filePath].sinks++
                }
            }
        }
    }
}

$Stacks = @()
if ($HasJava)   { $Stacks += 'Java / JVM' }
if ($HasNode)   { $Stacks += 'Node.js / TypeScript' }
if ($HasPython) { $Stacks += 'Python' }
if ($HasGo)     { $Stacks += 'Go' }
if ($HasDotNet) { $Stacks += '.NET / C#' }
$Ecosystem = if ($Stacks.Count -gt 1) { "Polyglot ($($Stacks -join ', '))" } elseif ($Stacks.Count -eq 1) { $Stacks[0] } else { 'Generic' }

if ($FrameworkSet.Contains('Express.js') -or $FrameworkSet.Contains('Fastify') -or $FrameworkSet.Contains('Koa') -or $FrameworkSet.Contains('Hono')) {
    [void]$FrameworkSet.Remove('Express / Node Router')
}
$FrameworksList = @($FrameworkSet) | Sort-Object

# Build ranked Hotspot Files list (files with sinks or entryPoints+sinks, ranked by risk score)
$HotspotList = New-Object System.Collections.Generic.List[object]
foreach ($fKey in $FileStats.Keys) {
    $st = $FileStats[$fKey]
    if ($st.sinks -gt 0) {
        $defArr = @($st.defenses)
        $score = ($st.sinks * 3) + ($st.entryPoints * 2) - ($(if ($defArr.Count -gt 0) { 1 } else { 0 }))
        $HotspotList.Add([PSCustomObject]@{
            file        = $fKey
            riskScore   = $score
            entryPoints = $st.entryPoints
            sinks       = $st.sinks
            defenses    = @($defArr)
        })
    }
}
$HotspotsRanked = @($HotspotList | Sort-Object -Property riskScore -Descending | Select-Object -First 30)

$DefensesSummary = [PSCustomObject]@{
    filesWithAuthGuards           = $DefenseCounts['AuthGuard']
    filesWithParameterizedQueries = $DefenseCounts['ParamQuery']
    filesWithInputValidation      = $DefenseCounts['InputValidation']
    filesWithSecureCrypto         = $DefenseCounts['SecureCrypto']
}

$UnmatchedHandlerFiles = New-Object System.Collections.Generic.List[string]
if ($ScanType -ne 'Secrets') {
    foreach ($fp in $FilesToScan) {
        $normFp = $fp.Replace('\', '/')
        $looksLikeHandler = $HandlerFileRegex.IsMatch($normFp) -or ($HandlerDirRegex.IsMatch($normFp) -and -not (Test-IsSecurityConfig -FullPath $fp))
        if ($looksLikeHandler) {
            $epCount = if ($FileStats.ContainsKey($fp)) { $FileStats[$fp].entryPoints } else { 0 }
            if ($epCount -eq 0) {
                $UnmatchedHandlerFiles.Add($fp)
            }
        }
    }
}

$IndexObject = [PSCustomObject]@{
    schemaVersion              = '1.3'
    generatedAt                = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    scanType                   = $ScanType
    runDir                     = $RunDir
    targetSlug                 = $TargetSlug
    targetFolders              = @($ResolvedTargets)
    ecosystem                  = $Ecosystem
    frameworks                 = @($FrameworksList)
    filesScannedCount          = $FilesToScan.Count
    filesIgnoredCount          = $FilesIgnoredCount
    defensesSummary            = $DefensesSummary
    hotspotsCount              = $HotspotsRanked.Count
    hotspots                   = @($HotspotsRanked)
    securityConfigs            = @($SecurityConfigs.ToArray())
    entryPointsCount           = $EntryPoints.Count
    entryPoints                = @($EntryPoints.ToArray())
    unmatchedHandlerFilesCount = $UnmatchedHandlerFiles.Count
    unmatchedHandlerFiles      = @($UnmatchedHandlerFiles.ToArray())
    sinksCount                 = $Sinks.Count
    sinks                      = @($Sinks.ToArray())
    secretHitsCount            = $SecretHitLocations.Count
    secretHitLocations         = @($SecretHitLocations.ToArray())
}

$IndexPath = Join-Path $RunDir 'pre-scan-index.json'
$IndexObject | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $IndexPath -Encoding UTF8

$FrameworkSummary = if ($FrameworksList.Count -gt 0) { $FrameworksList -join ', ' } else { 'None fingerprinted' }

# Generate pre-populated scan-progress.md with Priority Hotspots & Global Defenses at top
$ProgressLines = New-Object System.Collections.Generic.List[string]
$ProgressLines.Add('# SAST Scan Progress & Attack Surface Inventory')
$ProgressLines.Add('')
$ProgressLines.Add("**Run Directory**: ``$RunDir``")
$ProgressLines.Add("**Target(s)**: $($ResolvedTargets -join ', ')")
$ProgressLines.Add("**Detected Ecosystem**: $Ecosystem")
$ProgressLines.Add("**Detected Frameworks**: $FrameworkSummary")
$ProgressLines.Add("**Scan Type**: $ScanType")
$ProgressLines.Add("**Files Indexed / Ignored**: $($FilesToScan.Count) scanned, $FilesIgnoredCount excluded")
$ProgressLines.Add("**Global Defense Signals**: AuthGuards=$($DefenseCounts['AuthGuard']), ParamQueries=$($DefenseCounts['ParamQuery']), InputValidation=$($DefenseCounts['InputValidation']), SecureCrypto=$($DefenseCounts['SecureCrypto'])")
$ProgressLines.Add("**Pre-Scan Index**: ``pre-scan-index.json`` ($($HotspotsRanked.Count) hotspots, $($EntryPoints.Count) entry points, $($UnmatchedHandlerFiles.Count) unmatched handlers, $($Sinks.Count) sinks, $($SecretHitLocations.Count) secret locations)")
$ProgressLines.Add('**Status**: pre-scan-complete (ready for Pass 1 Delta Check, Step 1.5 Config & Pass 2 Taint)')
$ProgressLines.Add('')
$ProgressLines.Add('---')
$ProgressLines.Add('')
$ProgressLines.Add("## 0. Priority Hotspot Files ($($HotspotsRanked.Count))")
if ($HotspotsRanked.Count -eq 0) {
    $ProgressLines.Add('- [ ] No sink hotspots flagged')
} else {
    foreach ($hs in $HotspotsRanked) {
        $defs = if ($hs.defenses.Count -gt 0) { " | defenses: $($hs.defenses -join ',')" } else { ' | defenses: none' }
        $ProgressLines.Add("- [ ] [Score $($hs.riskScore)] ``$($hs.file)`` (entries: $($hs.entryPoints), sinks: $($hs.sinks)$defs)")
    }
}
$ProgressLines.Add('')
$ProgressLines.Add("## 1. Security Configurations ($($SecurityConfigs.Count))")
if ($SecurityConfigs.Count -eq 0) {
    $ProgressLines.Add('- [ ] No standard config files detected automatically')
} else {
    foreach ($cfg in $SecurityConfigs) {
        $ProgressLines.Add("- [ ] ``$($cfg.file)``")
    }
}
$ProgressLines.Add('')
$ProgressLines.Add("## 2. Discovered Entry Points ($($EntryPoints.Count))")
if ($EntryPoints.Count -eq 0) {
    $ProgressLines.Add('- [ ] None matched heuristic signatures (inspect router manually)')
} else {
    foreach ($ep in $EntryPoints) {
        $ProgressLines.Add("- [ ] [$($ep.kind)] ``$($ep.file):$($ep.line)``")
    }
}
$ProgressLines.Add('')
$ProgressLines.Add("## 2.5. Unmatched Handler / Router Files for Delta Check ($($UnmatchedHandlerFiles.Count))")
if ($UnmatchedHandlerFiles.Count -eq 0) {
    $ProgressLines.Add('- [x] None (all handler-named files matched entry point signatures)')
} else {
    foreach ($uh in $UnmatchedHandlerFiles) {
        $ProgressLines.Add("- [ ] [Delta Check] ``$uh``")
    }
}
$ProgressLines.Add('')
$ProgressLines.Add("## 3. Flagged Dangerous Sinks ($($Sinks.Count))")
if ($Sinks.Count -eq 0) {
    $ProgressLines.Add('- [ ] None matched heuristic signatures')
} else {
    foreach ($sk in $Sinks) {
        $ProgressLines.Add("- [ ] [$($sk.category)] ``$($sk.file):$($sk.line)``")
    }
}

$ProgressPath = Join-Path $RunDir 'scan-progress.md'
$ProgressLines | Set-Content -LiteralPath $ProgressPath -Encoding UTF8

Write-Output "Pre-scan complete."
Write-Output "RUN_DIR: $RunDir"
Write-Output "Ecosystem: $Ecosystem | Frameworks: $FrameworkSummary"
Write-Output "Indexed: $($FilesToScan.Count) files | $($HotspotsRanked.Count) hotspots | $($SecurityConfigs.Count) configs | $($EntryPoints.Count) entry points | $($UnmatchedHandlerFiles.Count) unmatched handlers | $($Sinks.Count) sinks | $($SecretHitLocations.Count) secret locations"
