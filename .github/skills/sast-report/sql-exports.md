# SQL exports

Use for standalone SQL runs only. Derive both files from the same decisions as `findings.md`. Follow the [publication checks](SKILL.md).

- `summary.md` mirrors scope, coverage, subtype counts, priorities and review mode. Link to `findings.md` and its issue anchors.
- `findings.json` is UTF-8 JSON with `run`, `revision`, `target`, `sourceRevision`, `generatedAt` (UTC), `status` (assessment), `reviewMode`, `coverage`, `severityCounts`, `statusCounts`, `subtypeCounts` and `findings`. Use `null` for unknown scalars, including missing paths, lines or remediation. Keep arrays as arrays. State the gap in Markdown.
- `coverage.modules` and `coverage.endpoints` each use `reviewed` and `planned` counts. Accept `covered` as the legacy name for `reviewed` when reading earlier exports. `coverage.families` uses `reviewed`, `partial`, `needsExternalEvidence`, `notReviewed`, `notApplicable`, `inScope`, `excluded`, `undetermined` and `unresolvedIds`.
- New exports use `schemaVersion: 2`. `statusCounts` has exactly `Confirmed`, `Potential` and `Insufficient Evidence`, including zeros. Each item has `id`, `title`, `severity`, `confidence`, `status` (one of those keys), `subtype`, `locations` (root, path and lines), `description`, `evidence`, `impact`, `remediation` and `verification`. Use one primary subtype per ID or `Unspecified`. Recount each breakdown by key from the distinct records. Every ID and its status, severity and subtype must agree across outputs. For zero findings use `[]` and zero finding counts. Preserve actual coverage.
