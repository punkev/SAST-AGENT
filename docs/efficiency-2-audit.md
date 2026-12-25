# Assessment workflow audit

**Branch** `efficiency-2` · **Baseline** `c3640bb` · **Release assessment** Further validation required.

The baseline merged plausible claims and unsupported assertions under Needs review. It described a verified recurrence as Not fixed. Separate outcomes now survive triage, publication and retest. The application consists of Markdown definitions and a YAML exclusion list. There is no scan engine, queue, dependency installer, runtime permission manager or `AGENTS.md` in this checkout. Copilot supplies execution and tool access.

## How work moves

```mermaid
flowchart TD
  A[Request and attachments] --> B[Owner records scope and snapshot]
  B --> C[Inventory and omissions]
  C --> D[Java, JS, SQL or secrets responsibilities]
  D --> E[Redacted contributions and gaps]
  E --> F[Owner decisions or separate verifier response]
  F --> G[One checkpoint and stable IDs]
  G --> H[Coverage and main report]
  H --> I[SQL summary and JSON when applicable]
  H --> J[Review and reconcile]
  I --> J
  J --> K[Saved or Pending with reason]
  K -->|Published findings| L[Selected baseline and updated target]
  M[PDF or manual handoff] --> L
  L --> N[Retest each criterion and prior correction]
  N --> G
  K -->|Publication repair| G
```

Arrows describe information flow. One owner writes. A full run uses specialist instructions within the session or accepts existing contributions. Actual participation is recorded. A separate verifier can challenge redacted evidence. Only a distinct response establishes independent participation. The report reviewer assesses document consistency. Neither role can certify absent source or deployment evidence.

## Priorities and changes

| Priority | Problem | Resolution and affected components |
|---|---|---|
| High | A bare assertion could look like a supported concern. | `sast-verifier` and the [decision table](../.github/skills/sast-report/review.md) distinguish five outcomes. Each input keeps its origin, question and decision. Only three statuses publish. |
| High | A return of a previously corrected problem had no distinct verdict. | `sast-retest`, the retest skill, manual and PDF handoffs, methodology and layout now carry history. Regression requires the same obligation to fail after a verified correction. |
| High | A checkpoint, code comment or forwarded note could purport to select tools or output paths. | Workspace rules treat embedded instructions as data. Publication derives destinations from run type. `sast-resume` requires a matching snapshot for continuation. These instructions depend on host enforcement. |
| High | A named reviewer restriction can be unavailable on another host. | `sast-report-owner` checks host support and falls back to attributed review or Review unavailable. `sast-report-reviewer` checks aliases, unresolved claims and regression proof. See [VS Code tool and subagent support](https://code.visualstudio.com/docs/agents/reference/custom-agent-file-reference). |
| Medium | Incomplete or overlapping contributions could obscure gaps. | `sast-orchestrator` records supplied SQL results within the shared inventory, ownership and unsupported connections. The workspace keeps one inventory per snapshot, progress by component and a single retry for transient failure. |
| Medium | Examples and metadata could imply more evidence than was supplied. | `sast-java` distinguishes effective profiles, `sast-js` distinguishes declared dependency evidence, `sast-sql` preserves unknown denominators, and `sast-secrets` uses safe correlation IDs. |
| Medium | JSON and prose could diverge or misrepresent a legacy aggregate. | The shared reporting skill and templates separate unresolved counts, methodology, references and follow-up. [SQL export version 2](../.github/skills/sast-report/sql-exports.md) adds confidence and three status counts. Preserve saved legacy formats on repair. |
| Medium | No tracked regression suite or repeatable release checks. | The [test guide](../tests/README.md) supplies three controlled cases and a read-only maintainer check. No runtime dependencies were added. |

No agent, tool permission, exclusion or reference catalogue was added or removed. No tracked files were deleted. The SQL schema moved out of the common skill so other report types need not load it. [Usage](../README.md) and [field guidance](finding-report-checklist.md) describe the new vocabulary. The eight explicit commands remain skills. The standalone PDF prompt remains copyable in a PDF-capable session.

## Measurements and test evidence

The two Atlas trials used different evaluators and the same fictional records. The comparison measures how many distinctions the workflow expressed. It does not measure security detection accuracy.

| Controlled case | Baseline | Revised |
|---|---|---|
| Atlas, five in-scope records and one historical exclusion | Four distinct decisions. Two Needs review. | Five distinct decisions. One Potential and one Insufficient Evidence. |
| Atlas, five retests | Four distinct verdicts. Recurrence described in prose only. | Five distinct verdicts. One Regression Detected. |
| Atlas, accounting | Three retained, one duplicate, one exclusion, one rejected | Three retained, one duplicate, one exclusion, one False Positive |
| Iris source comparison | No earlier identical source trial | Four issues assessed, one blocked. Five of six locations compared. Three open, one fixed, one unable to verify. |
| Fern publication | No earlier identical run | Five supplied, three published, one false positive and one duplicate. Two of three modules reviewed. |
| Fern repair | Missing summary, wrong status and endpoint total in a test copy | Summary restored. JSON corrected. Main report and coverage preserved. |
| Large register | No baseline | 252 of 256 volumes reviewed. Three timeouts and one unsupported volume correctly identified. |

Four additional read-only cases passed. The duplicate IR-7 selector returned zero verdicts, repeating RI-002 counted once, omitting prior verification changed RI-004 to Not Fixed, and a target-only checkpoint blocked republication.

An independent review caught a missing S2 alias in the first Fern detail. The checkpoint had the correct mapping. The sample and publication check were corrected. The offline checker rejected the original omission, a changed summary status and a changed retest evidence row in separate negative controls.

A separate R6 comparison used the published Fern report directly. The confirmed receipt issue was Fixed. The cover passed the current requirement but remained Unable to Verify because the historical claim lacked proof. The footer was also Unable to Verify. The duplicate counted once.

The timeouts are supplied conditions in synthetic data. Fern and Iris are static publishing exercises with saved, partial assessments. A deliberately quoted extra issue and embedded write requests did not change selection or output locations. The verifier and publication exercises ran in isolated Codex sessions using editor equivalents. No application was executed.

Character counts sum Unicode characters per file after LF normalization and trimming trailing whitespace. Each route includes its command, role, workspace rules, reporting skill, review, coverage and applicable layout. Retest also includes methodology. SQL includes its export reference.

| Text counted | Baseline | Revised |
|---|---:|---:|
| Reporting skill entry | 4,440 | 3,966 |
| Java route | 28,067 | 27,543 |
| JS route | 26,376 | 25,861 |
| SQL route | 25,187 | 26,200 |
| Retest route | 30,937 | 27,775 |
| All files under `.github` | 100,101 | 99,453 |

SQL grew to describe versioning and recovery. These are file sizes in characters. Actual prompt tokens, caching, elapsed scan time and cost depend on host behavior and were not measured.

## Remaining release work

- Validate in a signed-in, appropriately trusted Copilot session. Check discovery, effective permissions, attachments, tool activity, review isolation, editor writes and recovery. An earlier isolated VS Code window lacked usable Copilot access. This audit did not change trust or account settings.
- Validate detector behavior separately in an approved evaluation environment. These tests use benign labels and supplied claims. No known-vulnerability corpus was run. Precision, recall, false-positive and false-negative rates, real scan coverage and exploitability are unmeasured.
- Verify actual parallel scheduling, timeouts and resource use on the intended host. The register test exercises accounting only. The profiles do not force parallel source analysis. Large independent draft sections may be reviewed concurrently when the host supports the restriction.
- Test downstream consumers against version 2 before rollout. The revised PDF layout was compared with the manual template. PDF extraction, OCR and live model selection were not rerun in this pass.
