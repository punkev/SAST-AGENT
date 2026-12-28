# SAST Agent for VS Code

This repository contains GitHub Copilot agents, skills and review instructions. It supports static assessments of attached source, review of existing findings and verification of previously reported fixes. Coverage depends on the supplied project and evidence. A saved report can describe a partial assessment.

## Start a review

Open the repository in a workspace where Copilot Chat can load its project instructions. Attach the intended project folders and identify the target revision if known. For automatic evidence review, select the matching owner below before using a command. If the roles do not appear, check the selected workspace, Copilot sign-in or model availability, and Restricted Mode.

| Command | Owner | Scope | Output under `.sast-agent/output/reports/` |
|---|---|---|---|
| [/scan](.github/skills/scan/SKILL.md) | [sast-orchestrator](.github/agents/sast-orchestrator.agent.md) | Combined Java, JavaScript and secrets results | `SAST Run N/findings.md` |
| [/scan-java](.github/skills/scan-java/SKILL.md) | [sast-java](.github/agents/sast-java.agent.md) | Java and Spring | `Java Run N/findings.md` |
| [/scan-js](.github/skills/scan-js/SKILL.md) | [sast-js](.github/agents/sast-js.agent.md) | JavaScript, Node.js and TypeScript | `JS Run N/findings.md` |
| [/scan-sql](.github/skills/scan-sql/SKILL.md) | [sast-sql](.github/agents/sast-sql.agent.md) | SQL across the requested modules | `SQL Check Run N/findings.md`, `summary.md` and `findings.json` |
| [/scan-secrets](.github/skills/scan-secrets/SKILL.md) | [sast-secrets](.github/agents/sast-secrets.agent.md) | Production and test results, separated and redacted | `Secrets Run N/secrets-findings.md` |
| [/retest](.github/skills/retest/SKILL.md) | [sast-retest](.github/agents/sast-retest.agent.md) | Original findings against updated source | `Retest Run N/retest-report.md` |
| [/resume-scan](.github/skills/resume-scan/SKILL.md) | [sast-resume](.github/agents/sast-resume.agent.md) | Continue work or repair publication | Same folder and IDs for the same assessment |
| [/rescan](.github/skills/rescan/SKILL.md) | [sast-resume](.github/agents/sast-resume.agent.md) | Repeat an assessment from its prior scope | New run of the same type |
| [/sast-report](.github/skills/sast-report/SKILL.md) | Current owner | Format existing evidence or repair a report | Existing run or a new run of the supplied type |

## Choose a profile

The five scan commands accept `profile=<name>`. The default is `standard`. Profiles narrow the assignment or select another workflow. They grant no tools. See the [profile rules](.github/skills/scan/profiles.md).

| Request | Result |
|---|---|
| `/scan` | Standard assessment of the requested supported modules, with coverage gaps disclosed |
| `/scan-java profile=quick Only: catalog` | Focused report for the named module |
| `/scan profile=comprehensive` | Family summary and module-by-family evidence table |
| `/scan-js profile=changes-only` with a baseline, target revision and change list | Separate report limited to the supplied changes |
| `/sast-report` or `/scan profile=report-only` | Publish supplied evidence without application reads |
| `/retest` or `/scan profile=retest` | Reassess selected original issues against the updated source |

`/resume-scan` uses the [saved work register](.github/skills/resume-scan/progress.md) for a matching snapshot and selection. A repeat batch counts once. Correcting evidence reopens dependent decisions and invalidates stale approval. `/rescan` creates a fresh run. An unknown or changed snapshot cannot inherit completed work.

## From input to report

1. The owner records scope, inventory and exclusions in `scan-progress.md`. The [workspace rules](.github/copilot-instructions.md) limit edits to report files and prohibit terminals and scripts. [Source exclusions](.sast-agent/config/ignore-paths.yml) apply to the application. Only the secrets review includes eligible test files.
2. Specialists use a [shared handoff](.github/skills/sast-report/handoff.md) for evidence and gaps, including zero results. Send only changes after the first batch. The owner tracks one inventory per snapshot, counts replays once and revisits decisions affected by changes.
3. The owner collects [independent evidence reviews](.github/skills/sast-report/delegation.md) and records [a decision](.github/skills/sast-report/review.md) per input, including contrary evidence, confidence and reasons for rating changes. Only a separate verifier's response counts as independent. The report separates Confirmed, Potential and Insufficient Evidence. Exclusions, false positives and duplicate mappings remain in the checkpoint.
4. The owner applies the reporting skill once, including for partial or empty results. Each run includes `coverage.md` and `scan-progress.md`. The [findings layout](.github/skills/sast-report/report-template.md) opens with priorities, severity by status, limitations and a linked index. The [retest layout](.github/skills/sast-report/retest-report-template.md) instead compares original severity with current verdicts.

Source work stays in the active owner’s session. Delegation starts only with redacted assessment records. A combined report separates language-level SQL observations from supplied specialist results. Use `/scan-sql` for the dedicated assessment and exports. Coverage accounts for all 42 families, including exclusions and unknown applicability. The exclusions skip several dependency lockfiles. A manifest alone cannot confirm a resolved version.

## Automatic evidence review

When new results are ready, the owner requests independent comments before writing the final decisions. The [review assignment table](.github/skills/sast-report/delegation.md) lists the exact names and response rules.

| Scope | First group of reviewers | Final verification |
|---|---|---|
| All 42 families, including standard Java and JS | All seven area reviewers and the separate [SQL evidence reviewer](.github/agents/sast-review-sql.agent.md) | [Independent verifier](.github/agents/sast-evidence-verifier.agent.md) |
| SQL only | Area B and SQL evidence reviewer | Independent verifier |
| Secrets only | Area F | Independent verifier |
| Narrow selection or retest | Applicable areas and SQL if 02 is in scope | Independent verifier, including unmapped records |

The first group can work in parallel. The verifier receives the underlying facts without the other reviewers' ratings. These nine helpers accept redacted messages only and declare no tools. They cannot perform separate application scans. The owner resolves differences and writes one report. A scope-only reply cannot verify a finding. An unchanged publication retry reuses the saved decisions.

Look for actual [subagent calls in VS Code](https://code.visualstudio.com/docs/agents/run/subagents) and compare them with the **Evidence review** section of `scan-progress.md`. The report discloses missing replies, unsupported delegation and partial verification. A saved report can have unavailable evidence review.

## Review catalog

The [seven review areas](docs/web-security-coverage.md) group all 42 reporting families. The [24 categories](.github/skills/sast-report/catalog.md) add detail across families. For example, a file-sharing issue can carry tag `T16` and reference families 14 and 28 while retaining one finding ID. Only families 01–42 receive coverage states. Existing reports without tags remain valid.

## Retest previously reported issues

1. Attach a published `findings.md` or `secrets-findings.md` directly. For another source, use the [PDF conversion prompt](.sast-agent/templates/pdf-to-retest-prompts.md) in a PDF-capable chat or fill the [manual template](.sast-agent/templates/retest-issue-template.md). Save that handoff as `reported-issues.md` and check its counts and citations.
2. Include the updated project. Select `sast-retest` or run `/retest` for all listed issues. To narrow the selection, use `/retest Only: FINDING-002, FINDING-017`. Use the local key for repeated titles or IDs.
3. Open `.sast-agent/output/reports/Retest Run N/retest-report.md`. The [report](.github/skills/sast-report/retest-report-template.md) includes a severity and verdict summary, then the evidence, decision and next action for each issue. The same directory holds `coverage.md` and `scan-progress.md`.

The [decision rules](.github/instructions/retest-methodology.instructions.md) distinguish Fixed, Partially Fixed, Not Fixed, Regression Detected and Unable to Verify. Supply any intervening verified correction to establish a regression. Source review alone cannot confirm deployment or runtime behavior. A missing reference is listed separately and never expands your selection. A report can be saved even if verification is partial.

## Publication and independent review

The checkpoint separates assessment status from publication. **Collecting** means evidence is arriving. **Pending** means publication or repair is unfinished. Before marking **Saved**, the owner reopens the artifacts and checks [records, totals, evidence, files and review history](.github/skills/sast-report/publication.md). `Checks: r2 | Passed` records success for revision 2. A blocked check lists the discrepancy and next action. Documented coverage gaps can still yield a saved Partial report. Repair uses saved evidence. A different source revision requires a fresh assessment.

If automatic verification is unavailable, give the redacted handoff to [sast-verifier](.github/agents/sast-verifier.agent.md) in a separate session and return its response to the owner for the same revision. Applying verifier instructions in the owner’s session counts as owner review.

For a separate consistency check, select [sast-report-owner](.github/agents/sast-report-owner.agent.md) and identify an existing run. Only this role can request a separate draft check by the [read-only report reviewer](.github/agents/sast-report-reviewer.agent.md) when the host enforces that restriction. Otherwise use a separately supplied review or expect Review unavailable. A consistency check cannot establish application behavior.

The [VS Code agent reference](https://code.visualstudio.com/docs/agents/reference/custom-agent-file-reference) documents that the named subagent restriction is Local-only. A [skill command](https://code.visualstudio.com/docs/agent-customization/agent-skills) loads instructions in the current session. Select the matching agent to use its tool configuration. For Copilot, verify named selection and effective [empty worker tool lists](https://docs.github.com/en/copilot/reference/custom-agents-configuration) independently. Unavailable or uncertain capabilities must be reported. Keep target customizations outside the trusted workflow workspace.

New SQL exports use schema version 2 with separate status counts and confidence. Saved legacy reports keep their original vocabulary during repair. Reassessment uses the new decisions and retains the historical labels.

## Maintainer checks

Use the [offline workflow tests](tests/README.md) to check permissions, benchmark decisions and replay reporting, recovery and retesting. The [audit record](docs/efficiency-2-audit.md) records the earlier baseline, before evidence delegation.

## References

- [Coverage families and evidence limits](docs/web-security-coverage.md) and [coverage accounting](.github/skills/sast-report/coverage.md)
- [Detailed reporting checklist](docs/finding-report-checklist.md)
- [Web application](.github/instructions/owasp-checklist.instructions.md), [SQL](.github/instructions/sql-injection-checklist.instructions.md) and [secrets](.github/instructions/secret-detection.instructions.md) references

## License

MIT
