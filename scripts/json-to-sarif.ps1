<#
.SYNOPSIS
    Converts a SAST-AGENT findings.json file into SARIF 2.1.0 (findings.sarif) for VS Code SARIF Viewer and CI/CD.
.EXAMPLE
    .\scripts\json-to-sarif.ps1 -FindingsJsonPath ".\.sast-agent\output\SAST Run 1 - app\findings.json"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$FindingsJsonPath,

    [Parameter(Mandatory = $false)]
    [string]$SarifOutPath = ''
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $FindingsJsonPath)) {
    throw "Findings JSON file not found: $FindingsJsonPath"
}

if ([string]::IsNullOrWhiteSpace($SarifOutPath)) {
    $SarifOutPath = Join-Path (Split-Path -Parent $FindingsJsonPath) 'findings.sarif'
}

$Data = Get-Content -LiteralPath $FindingsJsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
$Findings = @()
if ($null -ne $Data.findings) {
    $Findings = @($Data.findings)
} elseif ($Data -is [System.Array]) {
    $Findings = @($Data)
}

function Get-SarifLevel {
    param([string]$Severity)
    switch ($Severity.ToUpperInvariant()) {
        'CRITICAL' { return 'error' }
        'HIGH'     { return 'error' }
        'MEDIUM'   { return 'warning' }
        default    { return 'note' }
    }
}

$RulesMap = @{}
$RulesList = New-Object System.Collections.Generic.List[object]
$ResultsList = New-Object System.Collections.Generic.List[object]

foreach ($f in $Findings) {
    $ruleId = if (-not [string]::IsNullOrWhiteSpace($f.cwe)) { $f.cwe } elseif (-not [string]::IsNullOrWhiteSpace($f.id)) { $f.id } else { 'SAST-000' }
    if (-not $RulesMap.ContainsKey($ruleId)) {
        $RulesMap[$ruleId] = $true
        $RulesList.Add([PSCustomObject]@{
            id               = $ruleId
            name             = if ($f.title) { $f.title } else { $ruleId }
            shortDescription = [PSCustomObject]@{ text = if ($f.title) { $f.title } else { $ruleId } }
            properties       = [PSCustomObject]@{
                severity = if ($f.severity) { $f.severity } else { 'MEDIUM' }
                cvss     = if ($f.cvssScore) { $f.cvssScore } else { $null }
            }
        })
    }

    $fileUri = if ($f.file) { ($f.file -replace '\\', '/') } else { 'unknown' }
    $startLine = if ($f.startLine -and [int]$f.startLine -gt 0) { [int]$f.startLine } else { 1 }
    $endLine = if ($f.endLine -and [int]$f.endLine -ge $startLine) { [int]$f.endLine } else { $startLine }

    $ResultsList.Add([PSCustomObject]@{
        ruleId  = $ruleId
        level   = Get-SarifLevel -Severity ([string]$f.severity)
        message = [PSCustomObject]@{
            text = "[$($f.id)] $($f.title) - $($f.impact)"
        }
        locations = @(
            [PSCustomObject]@{
                physicalLocation = [PSCustomObject]@{
                    artifactLocation = [PSCustomObject]@{ uri = $fileUri }
                    region           = [PSCustomObject]@{
                        startLine = $startLine
                        endLine   = $endLine
                    }
                }
            }
        )
    })
}

$SarifObject = [PSCustomObject]@{
    '$schema' = 'https://raw.githubusercontent.com/oasis-tcs/sarif-spec/master/Schemata/sarif-schema-2.1.0.json'
    version   = '2.1.0'
    runs      = @(
        [PSCustomObject]@{
            tool    = [PSCustomObject]@{
                driver = [PSCustomObject]@{
                    name           = 'SAST-AGENT'
                    informationUri = 'https://github.com/punkev/SAST-AGENT'
                    rules          = @($RulesList.ToArray())
                }
            }
            results = @($ResultsList.ToArray())
        }
    )
}

$SarifObject | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $SarifOutPath -Encoding UTF8
Write-Output "SARIF 2.1.0 exported: $SarifOutPath ($($ResultsList.Count) results)"
