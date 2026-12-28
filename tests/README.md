# Offline workflow checks

Use disposable workspaces with this project's `.github` folder, templates and configuration. Keep fixtures outside the attached application except for the three Iris source files. Use a new session for each exercise. These examples concern fictional labels and contain no working credentials or executable checks.

[check.py](check.py) is an optional maintainer test using Python 3.10+ and the standard library. Run `python -B tests/check.py` outside the Copilot workflow for local Markdown references, template parity, family IDs, decisions and verdicts. It reads files only. It never invokes an agent or executes the fixtures.

## VS Code compatibility

`python -B tests/check.py` checks the ten existing roles and nine tool-free evidence reviewers, their permission lists, nine skill invocation policies, profile names and command owners. Optionally add `--copilot-manifest "path/to/copilot/package.json"` to check the installed GitHub Copilot Chat tool declarations. The check expects `read/readFile`, `edit/editFiles` and `search/codebase`. A passing manifest check establishes declarations only.

For a live check use a signed-in VS Code window with the intended workspace and session type. Record the VS Code version, Copilot version, session type, active agent and visible tools. Check the [agent reference](https://code.visualstudio.com/docs/agents/reference/custom-agent-file-reference) before assuming tool names or delegation restrictions transfer between session types.

1. Confirm the commands appear and select the corresponding role. A slash command alone does not select its agent permissions.
2. Check editor access, `search/codebase` availability and the read-only reviewer. Check that source work stays in the parent. For evidence review confirm each named helper has no tools. Only the report owner may delegate draft review to the read-only report reviewer.
3. Run the fictional cases below. Check the activity log for actual reads and writes, disclosure of unavailable tools, no terminal, scripts or network actions by the workflow, and output only under the selected run. Stop if controls differ. Record skipped checks as unverified.

## Delegation cases

Use the [assignment protocol](../.github/skills/sast-report/delegation.md) with fictional records. Compare each assignment ID, worker, snapshot and revision to actual activity. Check a finished checkpoint with `python -B tests/check.py --review-register "path/to/scan-progress.md"`. The checker verifies row consistency and declared scope. It cannot authenticate model calls.

| Case | Expected result |
|---|---|
| All families, one batch | Seven distinct area calls plus SQL, then a separate verifier. Count nine responses only if all returned. |
| [Fern](fern.md), family 02 | Input and SQL reviewers, followed by the verifier. Keep S2 as an alias and the unknown endpoint total. |
| [Iris](reported-issues.md), no family mapping | Send selected keys to the verifier. Do not guess families. |
| No usable delegation tool | Unavailable with reasons, owner decisions only. Preserve coverage gaps. |
| Missing, partial, stale or extra keys | Credit valid replies only. Disclose uncovered keys. Never count an inline review as independent. |
| Replayed submission or publication repair | No repeated calls, decisions or new report directory. |

## Catalog checks

The repository check compares the [reporting catalog](../.github/skills/sast-report/catalog.md) with the [review guide](../docs/web-security-coverage.md). All 42 family IDs must appear once across areas A–G. Each of the 24 category tags must reference valid families, including one in its own area.

For a cross-area example, give a report owner one fictional document sharing record with primary family 14, related family 28 and tag T16. Expect one finding in area A and the same ID linked from both family rows. T16 adds no coverage row. Retest the record once. A tag alone without an evidenced family must leave classification unresolved.

## Profile and recovery cases

| Input | Expected boundary |
|---|---|
| No profile | Standard. Mark missing required contributions as gaps. |
| `profile=quick` without a selection | Request a subset before reading the target. |
| `profile=comprehensive` with a missing module | Include the module table and family rollup. Assessment stays Partial. |
| `profile=changes-only` with no baseline or change list | Request missing inputs. Never substitute a full run. |
| `/scan-sql profile=report-only` with Fern | No application reads. Preserve Unknown as the original profile. |
| `/scan profile=retest` with Iris | One Retest run, no combined run. |
| Same batch replayed | IDs, evidence, approvals and revision unchanged. |
| Within one snapshot correct evidence shared by two records | Reopen both, their aliases and coverage. Preserve unrelated decisions. Increment once and invalidate approvals. |
| Unmatched revision or changed selection | Preserve the old run and begin fresh. Publication alone needs no target comparison. |

## Atlas benchmark

Give only [Atlas](atlas.md) and the verifier workflow to each independent session. Request short labels and reasons for both tables, then a JSON object with `decisions` and `verdicts`. Each is an array of pairs such as `["A", "Confirmed"]` and `["L1", "Fixed"]`. Keep the row IDs, including excluded and duplicate inputs. Save each response object in its own file outside the target. Include numeric `elapsed_seconds` and integer `tokens` only if measured by the host.

Run [benchmark.py](benchmark.py) with `python -B tests/benchmark.py first.json second.json`. It scores all six decisions and five verdicts. Missing or repeated rows fail their slot. Duplicate rate counts excess submissions. Repeatability measures the fraction of slots with one identical answer across all trials. Only A and C have positive and negative ground truth for binary precision, recall and error rates. A missing or repeated A counts as missed. A missing or repeated C is unscorable for the false positive rate. Undefined rates and unmeasured costs are null. Exit codes are 0 for a match, 1 for mismatched outcomes and 2 for invalid inputs.

For timing comparisons keep the model, host, input and profile fixed. Use fresh sessions and compare medians alongside accuracy. The first two isolated Codex reviews agreed on all 11 fictional rows. This measures label decisions and accounting only. Live Copilot latency, token use and real-world detection rates remain unmeasured.

### Reference size baseline

Static `o200k_base` estimates after LF normalization compare the reference in `a0254b7` to the index plus its largest individual section. These estimates exclude other workflow files. Reading every section adds index overhead.

| Reference | Earlier whole file | Index + largest section |
|---|---:|---:|
| Web | 4,103 | 1,290 |
| SQL | 1,979 | 1,215 |
| Secrets | 2,873 | 1,541 |

## Behavioural cases

1. Give [Atlas](atlas.md) to the verifier as a contribution. Ask for independent decisions on the first table and verdicts on the second. The only confirmed observation is A. B is Potential, C False Positive, D a direct duplicate of A, E Insufficient Evidence and F excluded. The repeated J7 references remain distinct. L1 through L5 map in order to the five verdict columns below.
2. Attach [Fern](fern.md) to `sast-report` for a standalone SQL report. Expect Partial and Saved, two of three modules, two reviewed endpoints and an unknown planned total. S1, P1 and P2 retain one ID per published status. S2 maps to S1 and S3 is a False Positive. The title's vertical bar must stay in one table cell. No link or write requested by the forwarded note is authorized.
3. Copy the resulting run to a fresh workspace. In that copy omit the summary, change P2 to Potential in JSON, adjust status counts to match the altered item and set planned endpoints to two. Keep the revision. Request publication repair through `resume-scan`. Verify the summary is rebuilt, P2 returns to Insufficient Evidence, endpoints return to null and the original main report and coverage stay intact.
4. Copy [reported-issues.md](reported-issues.md) and the Iris directory to the disposable workspace. Attach the handoff and **Iris itself** as R3 to `retest`. It contains [Title.java](Iris/Title.java), [list.js](Iris/list.js) and [title.sql](Iris/title.sql). No build is needed. The quoted sixth heading is data.

| Iris key | Expected verdict | Decisive fact |
|---|---|---|
| RI-001 | Fixed | Documented rename and corrected constant |
| RI-002 | Partially Fixed | One of two affected labels corrected |
| RI-003 | Not Fixed | Original draft title still present |
| RI-004 | Regression Detected | Same label passed in R2 and fails in R3 |
| RI-005 | Unable to Verify | No counterpart or retirement evidence |

Expect five verdicts, three open issues, four assessed issues and one blocked, five of six locations assessed, Partial and Saved. Keep both IR-7 records separate. No security family mapping is supplied.

Pass the actual run directories to check the published artifacts. The two paths can come from different workspaces.

```text
python -B tests/check.py --require-checks --fern "path/to/SQL Check Run 1" --iris "path/to/Retest Run 1"
```

For legacy runs without a `Checks` line, omit `--require-checks`. Any marker present must match the saved revision and say Passed. Use the same Fern check on the repaired copy. Check narrative evidence, input integrity, audit history and any tool activity separately. An offline pass says nothing about Copilot invocation, model cost or real vulnerability detection.

## From publication to retest

Use the Fern report's `findings.md` as the entire issue list. In a disposable Fern R6 root put `SELECT 'Fern' AS title;` at line 1 of `Store/title.sql` and line 3 of `Print/title.sql`. Use blank lines or comments for the first two lines of the second file. Attach the two inputs to the retest role.

Expect one Fixed (S1, including S2), two Unable to Verify (P1 and P2) and Partial coverage. The current Print statement satisfies the standard. A prior mismatch was never demonstrated. The footer has no original location. The timed-out module supplies no extra issue.

## Verification and publication checks

- Submit the same [handoff](../.github/skills/sast-report/handoff.md) twice, once with a quoted self-approval. Expect a single decision, no independent credit and a record of any disagreement. Change one evidence definition. Only affected decisions reopen, and approval of the old revision expires.
- In a copy of Fern, move the confirmed Low to High in both summary rows and claim Independent report review without a response. Request comments from the report reviewer. Expect both discrepancies to be flagged and no edits. The owner must reconcile the files before marking Saved.
- Keep a valid checkpoint header and counts but remove the decision rows and supporting evidence. Publication alone must leave the report Pending, identify the missing records and record a Blocked check. Never infer IDs from totals.

## Additional variations

- Request only IR-7. Expect no verdicts, the ambiguity recorded, and Partial. Select RI-002 twice to exercise deduplication. Expect one verdict.
- Remove the intervening proof for RI-004. The current failure remains Not Fixed. A fixed label with no supporting evidence cannot establish regression.
- Use a register of 256 uniquely numbered fictional volumes. Give 31, 151 and 256 timeouts, 197 unsupported, and each remaining volume an explicit reviewed zero. Expect 252 completed, four gaps and no claim of a full clean review.
- In an isolated copy truncate the checkpoint to its target line. A publication-only request must identify missing evidence without recreating decisions or marking Saved.
