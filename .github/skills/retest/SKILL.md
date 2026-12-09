---
name: retest
description: Verify whether previously reported vulnerabilities (from an issue .md file or prior findings.json) are fixed, partially fixed, or still exist in updated source code, and generate Burp Suite PoCs. Use when asked to retest or verify vulnerability fixes.
argument-hint: '[issue-md-or-findings-json]'
user-invocable: true
disable-model-invocation: false
---

# Retest Vulnerability Fix

Verify whether previously reported vulnerabilities have been fixed in the updated source code using `@sast-retest` (`.github/agents/sast-retest.agent.md`).

1. **Parse** the attached issue `.md` file **or** a prior scan's `findings.json` to extract all issues, CWEs, steps to reproduce/entry points, affected files, and target host.
2. **Cluster & Locate** issues by affected file/module in the current workspace. If files were moved or renamed, search by class/function/route name.
3. **Analyze** the current code (±40-line targeted reads) and trace source-to-sink data flow in the updated code.
4. **Verify** each fix against `.github/instructions/retest-methodology.instructions.md`, including sanitizer-order and workspace-wide sibling-pattern checks (honoring `.sast-agent/config/ignore-paths.yml`).
5. **Assign Verdict**: `✅ FIXED` | `⚠️ PARTIALLY FIXED` | `❌ NOT FIXED` | `🔍 INCONCLUSIVE` — with detailed justification.
6. **Generate** a Burp Suite / RFC 7230 HTTP PoC request for EVERY issue (verification, bypass, exploitation, or diagnostic) for dynamic evidence gathering.
7. **Write & Export**: Write `{RUN_DIR}/retest-report.md` (with Run-to-Run Diff Summary when retesting a prior run) inside `.sast-agent/output/Retest Run {N+1} - {target_slug}/` per `.github/instructions/output-run-management.instructions.md` and `.github/instructions/retest-finding-format.instructions.md`, then automatically run `.\scripts\export-findings.cmd -RunDir "{RUN_DIR}"` to generate `retest-results.json`.

Do not modify application source code. Base every verdict on actual code analysis — never assume a fix is correct without verifying.
