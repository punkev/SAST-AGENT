<#
.SYNOPSIS
    Deterministic Markdown -> JSON + SARIF Exporter for SAST-AGENT.
.DESCRIPTION
    Parses findings.md, secrets-findings.md, and/or retest-report.md inside a RUN_DIR to
    deterministically generate findings.json, findings.sarif (SARIF 2.1.0), and retest-results.json
    without wasting LLM output tokens rewriting structured data.
.EXAMPLE
    .\scripts\export-findings.cmd -RunDir ".\.sast-agent\output\SAST Run 1 - orders-api"
    .\scripts\export-findings.cmd
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$RunDir = '',

    [Parameter(Mandatory = $false)]
    [string]$OutputRoot = '',

    [Parameter(Mandatory = $false)]
    [switch]$SkipSarif
)

$ErrorActionPreference = 'Stop'

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RepoRoot = Split-Path -Parent $ScriptDir
if ([string]::IsNullOrWhiteSpace($OutputRoot)) {
    $OutputRoot = Join-Path $RepoRoot '.sast-agent\output'
}

if ([string]::IsNullOrWhiteSpace($RunDir)) {
    if (-not (Test-Path -LiteralPath $OutputRoot)) {
        throw "Output root not found: $OutputRoot"
    }
    $LatestDir = Get-ChildItem -LiteralPath $OutputRoot -Directory | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($null -eq $LatestDir) {
        throw "No run directories found under $OutputRoot"
    }
    $RunDir = $LatestDir.FullName
} else {
    $RunDir = (Resolve-Path -LiteralPath $RunDir).Path
}

function Parse-FileAndLines {
    param([string]$BlockText)
    $result = @{ file = ''; startLine = 1; endLine = 1 }
    if ($BlockText -match '\*\*File\*\*\s*:\s*\[[^\]]+\]\((file:///[^)#]+)(?:#L(\d+)(?:-L(\d+))?)?\)') {
        $rawUri = $Matches[1] -replace '^file:///+', ''
        $result.file = [System.Uri]::UnescapeDataString($rawUri)
        if ($Matches[2]) { $result.startLine = [int]$Matches[2] }
        if ($Matches[3]) { $result.endLine = [int]$Matches[3] } else { $result.endLine = $result.startLine }
    } elseif ($BlockText -match '\*\*Current File\*\*\s*:\s*\[[^\]]+\]\((file:///[^)#]+)(?:#L(\d+)(?:-L(\d+))?)?\)') {
        $rawUri = $Matches[1] -replace '^file:///+', ''
        $result.file = [System.Uri]::UnescapeDataString($rawUri)
        if ($Matches[2]) { $result.startLine = [int]$Matches[2] }
        if ($Matches[3]) { $result.endLine = [int]$Matches[3] } else { $result.endLine = $result.startLine }
    } elseif ($BlockText -match '\*\*File\*\*\s*:\s*`?([^`\r\n:]+):L?(\d+)(?:-L?(\d+))?`?') {
        $result.file = $Matches[1].Trim()
        $result.startLine = [int]$Matches[2]
        if ($Matches[3]) { $result.endLine = [int]$Matches[3] } else { $result.endLine = $result.startLine }
    }
    return $result
}

function Get-SectionParagraph {
    param([string]$BlockText, [string]$HeadingRegex)
    if ($BlockText -match "(?ms)^###\s+$HeadingRegex[^\r\n]*\r?\n+(.*?)(?=^###\s+|^##\s+|^---|\z)") {
        $txt = ($Matches[1].Trim() -replace '\r?\n+', ' ')
        $txt = ($txt -replace '\s+', ' ').Trim()
        if ($txt.Length -gt 400) { $txt = $txt.Substring(0, 400) + '...' }
        return $txt
    }
    return ''
}

$FindingsList = New-Object System.Collections.Generic.List[object]
$TargetProject = (Split-Path -Leaf $RunDir) -replace '^[^-]+-\s*', ''
$Ecosystem = 'Unknown'

# 1. Parse findings.md
$FindingsMdPath = Join-Path $RunDir 'findings.md'
if (Test-Path -LiteralPath $FindingsMdPath) {
    $mdText = [System.IO.File]::ReadAllText($FindingsMdPath)
    if ($mdText -match '\*\*Target Project\*\*\s*:\s*([^\r\n]+)') { $TargetProject = $Matches[1].Trim() }
    if ($mdText -match '\*\*Ecosystem\*\*\s*:\s*([^\r\n]+)') { $Ecosystem = $Matches[1].Trim() }

    $headerMatches = [regex]::Matches($mdText, '(?m)^##\s+(FINDING-SQL-\d+|FINDING-\d+|COMPOSITE-\d+)\s*:\s*([^\r\n\[]+?)(?:\s*\[([^\]]+)\])?\s*$')
    for ($i = 0; $i -lt $headerMatches.Count; $i++) {
        $hm = $headerMatches[$i]
        $startIdx = $hm.Index
        $endIdx = if ($i + 1 -lt $headerMatches.Count) { $headerMatches[$i + 1].Index } else { $mdText.Length }
        $block = $mdText.Substring($startIdx, $endIdx - $startIdx)

        $fid = $hm.Groups[1].Value.Trim()
        $title = $hm.Groups[2].Value.Trim()
        $sev = if ($hm.Groups[3].Success) { $hm.Groups[3].Value.Trim().ToUpperInvariant() } else { 'MEDIUM' }
        if ($block -match '\*\*Severity\*\*\s*:\s*`?([A-Za-z-]+)`?') {
            $sev = $Matches[1].Trim().ToUpperInvariant()
        }

        $cvssScore = $null
        $cvssVector = ''
        if ($block -match '\*\*CVSS v3\.1\*\*\s*:\s*`?([0-9]+\.[0-9]+)`?(?:\s*\(`?([^)`\r\n]+)`?\))?') {
            $cvssScore = [double]$Matches[1]
            if ($Matches[2]) { $cvssVector = $Matches[2].Trim() }
        }

        $cwe = ''
        if ($block -match '\*\*CWE\*\*\s*:\s*`?(CWE-\d+)`?') {
            $cwe = $Matches[1]
        } elseif ($fid -like 'FINDING-SQL-*') {
            $cwe = 'CWE-89'
        }

        $loc = Parse-FileAndLines $block
        $entryPoint = ''
        if ($block -match '\*\*(?:Entry Point|Endpoint / Component|Target Endpoint)\*\*\s*:\s*`?([^\r\n`]+)`?') {
            $entryPoint = $Matches[1].Trim()
        }

        $impact = Get-SectionParagraph $block '(?:Impact|Escalated Impact|Non-Technical Justification)'
        $remediation = Get-SectionParagraph $block '(?:Remediation Steps|Unified Remediation Strategy)'

        $FindingsList.Add([PSCustomObject]@{
            id          = $fid
            title       = $title
            severity    = $sev
            cvssScore   = $cvssScore
            cvssVector  = $cvssVector
            cwe         = $cwe
            file        = $loc.file
            startLine   = $loc.startLine
            endLine     = $loc.endLine
            entryPoint  = $entryPoint
            impact      = $impact
            remediation = $remediation
        })
    }
}

# 2. Parse secrets-findings.md (never exporting unmasked values)
$SecretsMdPath = Join-Path $RunDir 'secrets-findings.md'
if (Test-Path -LiteralPath $SecretsMdPath) {
    $secText = [System.IO.File]::ReadAllText($SecretsMdPath)
    $secMatches = [regex]::Matches($secText, '(?m)^###\s+(SEC-(?:PROD|TEST)-\d+)\s*:\s*([^\r\n]+)$')
    for ($i = 0; $i -lt $secMatches.Count; $i++) {
        $sm = $secMatches[$i]
        $startIdx = $sm.Index
        $endIdx = if ($i + 1 -lt $secMatches.Count) { $secMatches[$i + 1].Index } else { $secText.Length }
        $block = $secText.Substring($startIdx, $endIdx - $startIdx)

        $sid = $sm.Groups[1].Value.Trim()
        $stitle = $sm.Groups[2].Value.Trim()
        $ssev = if ($sid -like 'SEC-PROD-*') { 'HIGH' } else { 'LOW' }
        if ($block -match '\*\*Severity\*\*\s*:\s*`?([A-Za-z]+)`?') {
            $ssev = $Matches[1].Trim().ToUpperInvariant()
        }
        $loc = Parse-FileAndLines $block
        $impact = ''
        if ($block -match '\*\*(?:Risk & Impact|Analysis)\*\*\s*:\s*([^\r\n]+)') {
            $impact = $Matches[1].Trim()
        }

        $FindingsList.Add([PSCustomObject]@{
            id          = $sid
            title       = $stitle
            severity    = $ssev
            cvssScore   = $null
            cvssVector  = ''
            cwe         = 'CWE-798'
            file        = $loc.file
            startLine   = $loc.startLine
            endLine     = $loc.endLine
            entryPoint  = 'Hardcoded Secret / Credential'
            impact      = $impact
            remediation = 'Revoke/rotate credential and load dynamically via KMS/Secret Manager or environment variables.'
        })
    }
}

$GeneratedAt = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')

if ((Test-Path -LiteralPath $FindingsMdPath) -or (Test-Path -LiteralPath $SecretsMdPath)) {
    $FindingsJsonObj = [PSCustomObject]@{
        schemaVersion = '1.0'
        generatedAt   = $GeneratedAt
        targetProject = $TargetProject
        ecosystem     = $Ecosystem
        runDir        = $RunDir
        findings      = @($FindingsList.ToArray())
    }
    $OutJsonPath = Join-Path $RunDir 'findings.json'
    $FindingsJsonObj | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $OutJsonPath -Encoding UTF8
    Write-Output "Exported JSON: $OutJsonPath ($($FindingsList.Count) findings)"

    if (-not $SkipSarif.IsPresent) {
        $SarifScript = Join-Path $ScriptDir 'json-to-sarif.ps1'
        & $SarifScript -FindingsJsonPath $OutJsonPath
    }
}

# 3. Parse retest-report.md if present
$RetestMdPath = Join-Path $RunDir 'retest-report.md'
if (Test-Path -LiteralPath $RetestMdPath) {
    $rtText = [System.IO.File]::ReadAllText($RetestMdPath)
    $sourceInput = ''
    if ($rtText -match '\*\*Source Issue File\*\*\s*:\s*([^\r\n]+)') { $sourceInput = $Matches[1].Trim() }

    $rtMatches = [regex]::Matches($rtText, '(?m)^##\s+(RETEST-\d+)\s*:\s*([^\r\n\[]+?)(?:\s*\[([^\]]+)\])?\s*$')
    $RetestResults = New-Object System.Collections.Generic.List[object]
    $Counts = @{ fixed = 0; partiallyFixed = 0; notFixed = 0; inconclusive = 0; newSibling = 0 }

    for ($i = 0; $i -lt $rtMatches.Count; $i++) {
        $rm = $rtMatches[$i]
        $startIdx = $rm.Index
        $endIdx = if ($i + 1 -lt $rtMatches.Count) { $rtMatches[$i + 1].Index } else { $rtText.Length }
        $block = $rtText.Substring($startIdx, $endIdx - $startIdx)

        $rid = $rm.Groups[1].Value.Trim()
        $rtitle = $rm.Groups[2].Value.Trim()
        $verdictRaw = if ($rm.Groups[3].Success) { $rm.Groups[3].Value.Trim() } else { 'INCONCLUSIVE' }
        if ($block -match '\*\*Verdict\*\*\s*:\s*`?([^`\r\n]+)`?') { $verdictRaw = $Matches[1].Trim() }

        $verdictNorm = 'INCONCLUSIVE'
        if ($verdictRaw -match 'PARTIALLY') { $verdictNorm = 'PARTIALLY FIXED'; $Counts.partiallyFixed++ }
        elseif ($verdictRaw -match 'NOT\s+FIXED') { $verdictNorm = 'NOT FIXED'; $Counts.notFixed++ }
        elseif ($verdictRaw -match 'FIXED') { $verdictNorm = 'FIXED'; $Counts.fixed++ }
        else { $verdictNorm = 'INCONCLUSIVE'; $Counts.inconclusive++ }

        $cwe = ''
        if ($block -match '\*\*CWE\*\*\s*:\s*`?(CWE-\d+)`?') { $cwe = $Matches[1] }

        $origId = ''
        if ($block -match '(FINDING-SQL-\d+|FINDING-\d+|SEC-(?:PROD|TEST)-\d+)') { $origId = $Matches[1] }

        $loc = Parse-FileAndLines $block
        $just = Get-SectionParagraph $block 'Verdict Justification'

        $RetestResults.Add([PSCustomObject]@{
            retestId          = $rid
            originalFindingId = $origId
            title             = $rtitle
            verdict           = $verdictNorm
            cwe               = $cwe
            file              = $loc.file
            startLine         = $loc.startLine
            endLine           = $loc.endLine
            justification     = $just
        })
    }

    $RetestJsonObj = [PSCustomObject]@{
        schemaVersion = '1.0'
        generatedAt   = $GeneratedAt
        sourceInput   = $sourceInput
        runDir        = $RunDir
        summary       = [PSCustomObject]$Counts
        results       = @($RetestResults.ToArray())
    }
    $OutRetestPath = Join-Path $RunDir 'retest-results.json'
    $RetestJsonObj | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $OutRetestPath -Encoding UTF8
    Write-Output "Exported Retest JSON: $OutRetestPath ($($RetestResults.Count) items)"
}
