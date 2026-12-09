---
agent: sast-retest
description: Verify whether previously reported vulnerabilities are fixed, partially fixed, or still exist and generate Burp PoCs.
---

# Retest Vulnerability Fix

Verify whether previously reported vulnerabilities have been fixed in the updated source code using `@sast-retest`.

1. **Parse** the attached issue `.md` file **or** a prior scan's `findings.json` to extract all issues, CWEs, steps to reproduce/entry points, affected files, and target host.
2. **Cluster & Locate** issues by affected file/module in the current workspace. If files were moved or renamed, search by class/function/route name.
3. **Analyze** the current code (±40-line targeted reads) and trace source-to-sink data flow in the updated code.
4. **Verify** each fix against `.github/instructions/retest-methodology.instructions.md`, including sanitizer-order and workspace-wide sibling-pattern checks.
5. **Assign Verdict**: `✅ FIXED` | `⚠️ PARTIALLY FIXED` | `❌ NOT FIXED` | `🔍 INCONCLUSIVE` — with detailed justification.
6. **Generate** a Burp Suite / RFC 7230 HTTP PoC request for EVERY issue (verification, bypass, exploitation, or diagnostic) for dynamic evidence gathering.
7. **Write** `{RUN_DIR}/retest-report.md` (with Run-to-Run Diff Summary when retesting a prior run) and `{RUN_DIR}/retest-results.json` inside `.sast-agent/output/Retest Run {N+1} - {target_slug}/` per `.github/instructions/output-run-management.instructions.md`.

Do not modify application source code. Base every verdict on actual code analysis — never assume a fix is correct without verifying.

