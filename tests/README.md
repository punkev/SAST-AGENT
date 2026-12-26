# Offline workflow checks

Use disposable workspaces with this project's `.github` folder, templates and configuration. Keep fixtures outside the attached application except for the three Iris source files. Use a new session for each exercise. These examples concern fictional labels and contain no working credentials or executable checks.

[check.py](check.py) is an optional maintainer test using Python 3.10+ and the standard library. Run `python -B tests/check.py` outside the Copilot workflow for local Markdown references, template parity, family IDs, decisions and verdicts. It reads files only. It never invokes an agent or executes the fixtures.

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
