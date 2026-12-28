# Contributor handoff

The owner assigns the run, revisions and scope. Return one redacted Markdown header per assignment, even for zero results. Repeat the record block per input. Use Unknown for missing facts. Omit transcripts.

```text
run_id: <owner's run>
report_revision: <assigned revision>
source_revision: <target snapshot>
contributor: <actual author or role>
scope: <profile, root, modules, environment, families>
coverage: <planned, reviewed, skipped or failed, reasons and next item>

record_id: <stable local key>
original_id: <supplied ID and source position>
classification: <primary family, related families and category tags if supplied, else Unknown>
claim: <observation, control, possible impact and proposed correction>
evidence: <evidence IDs with redacted citations and observations>
limitations: <missing links or conflicts>
verification_status: <submitted status or Unverified>
severity: <submitted rating>
confidence: <level and basis>
next_action: <correction or missing evidence>
```

Define evidence once per run, snapshot and contributor. Cite root, file, symbol and lines when available. Support connections and runtime claims. Retests include keys, criteria, instance results and gaps.

The owner maps legacy fields by meaning. Hold late batches apart until their assignment revision and evidence match. Exclude mismatched runs or snapshots with reasons. Flag unknown provenance. Within scope, key by contributor, root and record ID. Assign stable keys to collisions or missing IDs. Count identical replays once. Preserve conflicting versions for review.

For [delegated reviews](delegation.md) the owner sends only the permitted redacted subset of these fields. Omit code, file contents and proposed judgments from the verification request.

After the first batch send only changes. Include definitions absent from the matching checkpoint. Flag unresolved references. Reopen decisions affected by changed evidence.
