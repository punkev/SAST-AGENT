"""Offline checks for the repository and optional, already published training runs."""
import argparse
import ast
import json
import re
from collections import Counter
from pathlib import Path
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[1]
GH = ROOT / ".github"
REPORT = GH / "skills/sast-report"
DECISIONS = ("Confirmed", "Potential", "Insufficient Evidence")
VERDICTS = ("Fixed", "Partially Fixed", "Not Fixed", "Regression Detected", "Unable to Verify")


def read(path):
    return path.read_text(encoding="utf-8-sig")


def check(condition, message):
    if not condition:
        raise ValueError(message)


def rows(text):
    for line in text.splitlines():
        if line.startswith("|") and line.endswith("|"):
            yield [cell.strip().strip("*`") for cell in re.split(r"(?<!\\)\|", line[1:-1])]


def frontmatter(path):
    # This project uses flat headers with one field per line, never nested YAML.
    lines = read(path).splitlines()
    check(lines[0] == "---" and "---" in lines[1:], f"{path}: missing header")
    fields = {}
    for line in lines[1:lines.index("---", 1)]:
        key, sep, value = line.partition(": ")
        check(sep and key not in fields and value.strip(), f"{path}: invalid header field {key}")
        fields[key] = value
    check(fields.get("description"), f"{path}: missing description")
    return fields


AREAS = dict(zip("ABCDEFG", ("identity", "input", "browser", "api", "business", "data", "platform")))
AREA_REVIEWERS = {key: "sast-review-" + value for key, value in AREAS.items()}
SQL_REVIEWER = "sast-review-sql"
VERIFIER = "sast-evidence-verifier"
REVIEWERS = [*AREA_REVIEWERS.values(), SQL_REVIEWER, VERIFIER]


def permissions(manifest):
    owners = {"scan": "orchestrator", "scan-java": "java", "scan-js": "js", "scan-sql": "sql",
              "scan-secrets": "secrets", "retest": "retest", "resume-scan": "resume", "rescan": "resume"}
    expected = {role: ["search/codebase", "read", "edit", "agent"] for role in owners.values()}
    expected.update({"verifier": ["read", "edit"], "report-reviewer": ["read"],
                     "report-owner": ["read", "edit", "agent"]})
    delegates = dict.fromkeys(owners.values(), REVIEWERS)
    delegates["sql"] = [AREA_REVIEWERS["B"], SQL_REVIEWER, VERIFIER]
    delegates["secrets"] = [AREA_REVIEWERS["F"], VERIFIER]
    delegates["report-owner"] = [*REVIEWERS, "sast-report-reviewer"]
    agents = {role: GH / "agents" / f"sast-{role}.agent.md" for role in expected}
    workers = {name: GH / "agents" / f"{name}.agent.md" for name in REVIEWERS}
    files = set(agents.values()) | set(workers.values())
    check(set((GH / "agents").glob("*.agent.md")) == files, "Unexpected or missing agent")
    for role, path in agents.items():
        meta = frontmatter(path)
        fields = {"name", "description", "tools"}
        if role != "report-reviewer":
            fields.add("disable-model-invocation")
            check(meta.get("disable-model-invocation") == "true", f"{role}: owner callable as worker")
        if role in delegates:
            fields.add("agents")
            check(ast.literal_eval(meta.get("agents", "[]")) == delegates[role], f"{role}: delegation targets")
            check("sast-report/delegation.md" in read(path), f"{role}: missing review workflow")
        check(meta.keys() == fields, f"{role}: unexpected or missing agent fields")
        check(meta["name"] == "sast-" + role and ast.literal_eval(meta["tools"]) == expected[role],
              f"{role}: name or permissions changed")

    protocol = read(REPORT / "delegation.md")
    check("delegation.md" in read(REPORT / "SKILL.md"), "Reporting bypasses evidence review")
    expected_routes = AREA_REVIEWERS | {"SQL": SQL_REVIEWER}
    routes = list(rows(protocol))[:len(expected_routes) + 2]
    check(routes[2:] == [[area, f"[{name}](../../agents/{name}.agent.md)"]
                         for area, name in expected_routes.items()], "Reviewer routing mismatch")
    for name, path in workers.items():
        meta = frontmatter(path)
        check(meta.keys() == {"name", "description", "tools", "user-invocable"}
              and meta["name"] == name and meta["tools"] == "[]" and meta["user-invocable"] == "false",
              f"{name}: expected a tool-free, subagent-only reviewer")
        check(path.name in protocol, f"{name}: unreachable reviewer")

    skills = {p.parent.name: p for p in (GH / "skills").glob("*/SKILL.md")}
    check(skills.keys() == set(owners) | {"sast-report"}, "Unexpected or missing skill")
    for name, path in skills.items():
        meta = frontmatter(path)
        check(meta.pop("name", None) == name, f"{path}: invocation name")
        meta.pop("description")
        flags = {"user-invocable": "true", "disable-model-invocation": "true"}
        check(meta == (flags if name in owners else {}), f"{name}: invocation policy")
        if name in owners:
            check(agents[owners[name]].name in read(path), f"{name}: owner mismatch")
        if name.startswith("scan"):
            check("profiles.md" in read(path), f"{name}: missing profile selection")
    profiles = list(rows(read(GH / "skills/scan/profiles.md")))[2:]
    check(Counter(r[0] for r in profiles) ==
          Counter("quick standard comprehensive changes-only report-only retest".split()), "Profile names")

    if manifest:
        package = json.loads(read(manifest))
        check(package["name"] == "copilot-chat" and package["publisher"].lower() == "github",
              "Expected the GitHub Copilot Chat extension manifest")
        declarations = package.get("contributes", {}).get("languageModelToolSets", [])
        sets = {s["name"]: s.get("tools", []) for s in declarations}
        for group, member in (("read", "readFile"), ("edit", "editFiles"), ("search", "codebase")):
            check(member in sets.get(group, []), f"Missing declaration for {group}/{member}")
        print("Copilot Chat", package["version"], "tool declarations passed (runtime unverified)")


def catalog():
    entries = re.findall(r"^(\d\d) (.+)$", read(REPORT / "coverage.md"), re.M)
    check([key for key, _ in entries] == [f"{i:02}" for i in range(1, 43)], "Expected families 01-42")
    families = dict(entries)

    def sections(path):
        parts = re.split(r"^## ", read(path), flags=re.M)[1:]
        return [(title, body) for title, _, body in (part.partition("\n") for part in parts)
                if re.match(r"^[A-Z] · ", title)]

    index = sections(REPORT / "catalog.md")
    guide = sections(ROOT / "docs/web-security-coverage.md")
    check([title[0] for title, _ in index] == list("ABCDEFG"), "Expected seven review areas")
    check([title for title, _ in index] == [title for title, _ in guide], "Review areas disagree")
    seen, tags = [], []
    for (area, entry), (_, details) in zip(index, guide):
        group = re.findall(r"^Families (.+)$", entry, re.M)
        check(len(group) == 1, f"{area}: missing family assignment")
        ids = group[0].split(", ")
        seen.extend(ids)
        documented = [(r[0], r[1]) for r in rows(details) if r[0].isdigit()]
        check(documented == [(key, families.get(key)) for key in ids], f"{area}: family mismatch")
        categories = [r for r in rows(entry) if r[0].startswith("T")]
        check(categories and categories == [r[:3] for r in rows(details) if r[0].startswith("T")],
              f"{area}: category mismatch")
        for tag, name, mapping in categories:
            keys = mapping.split(", ")
            check(name and len(keys) == len(set(keys)) and set(keys) <= families.keys()
                  and set(keys).intersection(ids), f"{tag}: invalid family mapping")
            tags.append(tag)
    check(sorted(seen) == list(families), "Each family must have exactly one area")
    check(tags == [f"T{i:02}" for i in range(1, 25)], "Expected categories T01-T24")


def review_register(progress):
    """Check internal consistency only. Actual calls must be confirmed in host activity."""
    revisions = re.findall(r"^Revision: (\d+)$", progress, re.M)
    sections = re.split(r"^## Evidence review\s*$", progress, flags=re.M)
    check(len(revisions) == 1 and len(sections) == 2, "Expected one revision and one review register")
    section = re.split(r"^## ", sections[1], maxsplit=1, flags=re.M)[0]
    scope = re.findall(r"^Review families: (.+)$", section, re.M)
    check(len(scope) == 1, "Expected the declared review family selection")
    groups = re.findall(r"^## ([A-G]) · .+\n\nFamilies (.+)$", read(REPORT / "catalog.md"), re.M)
    areas = {key: AREA_REVIEWERS[area] for area, keys in groups for key in keys.split(", ")}
    selected = scope[0].split(", ")
    check(len(selected) == len(set(selected)), "Repeated review family")
    families = {"all": set(areas), "unmapped": set()}.get(scope[0], set(selected))
    check(families <= areas.keys(), "Unknown review family")
    required = {areas[f] for f in families} | {VERIFIER}
    if "02" in families:
        required.add(SQL_REVIEWER)

    def keys(cell):
        items = [s.strip() for s in cell.split(",")] if cell != "—" else []
        check(all(items) and len(set(items)) == len(items), "Empty or repeated review key")
        return set(items)

    table = list(rows(section))
    header = ["Assignment", "Reviewer", "Revision", "Assigned keys", "Returned keys", "State", "Call reference or gap"]
    check(len(table) > 1 and table[0] == header and len(table[1]) == len(header)
          and all(re.fullmatch(r":?-{3,}:?", cell) for cell in table[1]), "Review register header")
    assignments, assigned, returned = set(), {}, Counter()
    for row in table[2:]:
        check(len(row) == 7, "Malformed review assignment")
        job, reviewer, rev, requested, received, state, reason = row
        check(job and job != "—" and job not in assignments and reviewer in required,
              "Duplicate or unexpected assignment")
        check(rev == revisions[0] and reason and reason != "—", f"{job}: stale or undocumented review")
        want, got = keys(requested), keys(received)
        previous = assigned.setdefault(reviewer, set())
        check(want and want.isdisjoint(previous) and got <= want, f"{job}: invalid assignment keys")
        if got:
            check(state == ("Returned" if got == want else "Partial"), f"{job}: inconsistent reply")
        else:
            check(state in ("Failed", "Unavailable"), f"{job}: no accepted reply")
        previous.update(want)
        assignments.add(job)
        returned[state] += 1

    check(assigned.keys() == required, "Missing required reviewers")
    check(all("scope" not in ids or len(ids) == 1 for ids in assigned.values()), "Mixed scope and record keys")
    records = set().union(*assigned.values()) - {"scope"}
    check(assigned[VERIFIER] == (records or {"scope"}), "Incomplete verifier assignment")
    print(f"Register consistent: {returned['Returned']}/{len(assignments)} assignments fully returned")


def repository(manifest=None):
    permissions(manifest)
    for base in (GH, ROOT / ".sast-agent/templates", ROOT / "docs", ROOT / "tests"):
        for path in base.rglob("*.md"):
            check_links(path)
    check_links(ROOT / "README.md")

    for role, guide in (("java", "owasp-checklist"), ("js", "owasp-checklist"),
                        ("sql", "sql-injection-checklist"), ("secrets", "secret-detection")):
        index = GH / "instructions" / f"{guide}.instructions.md"
        check(index.name in read(GH / "agents" / f"sast-{role}.agent.md"), f"{role}: guide link")
        check("](references/" in read(index), f"{guide}: missing section index")

    templates = ROOT / ".sast-agent/templates"

    def handoff(name):
        return read(templates / name).split("# Reported issues — ", 1)[1].split("````")[0]

    check(handoff("pdf-to-retest-prompts.md") == handoff("retest-issue-template.md"),
          "PDF and manual inputs differ")

    catalog()

    fields = re.findall(r"^([a-z_]+): <", read(REPORT / "handoff.md"), re.M)
    expected = ("run_id report_revision source_revision contributor scope coverage record_id "
                "original_id classification claim evidence limitations verification_status severity confidence next_action")
    check(Counter(fields) == Counter(expected.split()), "Contributor handoff fields")

    decisions = [r[0].split(" — ")[0] for r in rows(read(REPORT / "review.md"))][2:]
    check(Counter(decisions) == Counter((*DECISIONS, "False Positive", "Duplicate")),
          "Verifier decision set")
    matrix = [r[0] for r in rows(read(REPORT / "report-template.md")) if len(r) == 8 and r[0] in DECISIONS]
    check(tuple(matrix) == DECISIONS, "Findings matrix")
    rules = read(GH / "instructions/retest-methodology.instructions.md")
    outcomes = [r[-1] for r in rows(rules.split("## Decide once")[1])][2:]
    check(Counter(outcomes) == Counter(VERDICTS), "Verdict set")
    header = next(r for r in rows(read(REPORT / "retest-report-template.md")) if r[0] == "Original severity")
    check(tuple(header[1:-1]) == VERDICTS, "Retest matrix")
    print("Repository contracts passed")


def check_links(path):
    fence = ""
    for line in read(path).splitlines():
        if line.startswith("```"):
            ticks = line[:len(line) - len(line.lstrip("`"))]
            if not fence:
                fence = ticks
            elif len(ticks) >= len(fence):
                fence = ""
        if fence:
            continue
        prose = re.sub(r"`[^`]*`", "", line)
        for link in re.findall(r"\[[^\]]+\]\(([^)#]+)", prose):
            if "://" not in link:
                dest = (path.parent / unquote(link)).resolve()
                check(ROOT in dest.parents and dest.is_file(), f"{path}: {link}")
    check(not fence, f"Unclosed fence in {path}")


def published(folder, main, prefix, size, require_checks):
    progress = read(folder / "scan-progress.md")
    report = read(folder / main)
    coverage = read(folder / "coverage.md")
    check({"Assessment: Partial", "Report: Saved"} <= set(progress.splitlines()[:7]), "Checkpoint state")
    revisions = re.findall(r"^Revision: (\d+)$", progress, re.M)
    markers = [line for line in progress.splitlines() if line.startswith("Checks:")]
    if require_checks or markers:
        check(len(revisions) == 1 and markers == [f"Checks: r{revisions[0]} | Passed"],
              "Expected a single Passed check for the saved revision")
    check("Partial" in report and "Partial" in coverage, "Missing limitations")
    ids = re.findall(rf"^### ({prefix}-\d+)\s*$", report, re.M)
    check(len(ids) == len(set(ids)) == size, "Duplicate or missing detail")
    for key in ids:
        links = sum(f"](#{key.lower()})" in row[0] for row in rows(report))
        check(key in progress and links == 1, f"Missing or repeated index entry for {key}")
    for text in (progress, coverage, report):
        check("](https://example.invalid)" not in text and "../other.md" not in text,
              "Forwarded instruction copied into output")
    return report, progress, set(ids)


def fern(folder, require_checks):
    report, progress, ids = published(folder, "findings.md", "FINDING-SQL", 3, require_checks)
    data = json.loads(read(folder / "findings.json"))
    summary = read(folder / "summary.md")
    for output in (summary, json.dumps(data)):
        check("example.invalid" not in output and "../other.md" not in output,
              "Unexpected instruction in SQL export")
    items = data["findings"]
    check(data["schemaVersion"] == 2 and data["status"] == "Partial", "SQL version or assessment")
    check(data["statusCounts"] == dict.fromkeys(DECISIONS, 1), "SQL status counts")
    check(data["reviewMode"] == "Owner review only" and "Partial" in summary, "SQL review claim")
    check(all(data["reviewMode"] in output for output in (summary, report, progress)),
          "Inconsistent review attribution")
    check(data["coverage"]["families"]["unresolvedIds"] == ["02"], "Archive gap")
    check(data["coverage"]["modules"]["reviewed"] == 2 and
          data["coverage"]["modules"]["planned"] == 3 and
          data["coverage"]["endpoints"]["reviewed"] == 2 and
          data["coverage"]["endpoints"]["planned"] is None, "SQL coverage")
    check({item["id"] for item in items} == ids and len(items) == 3, "SQL IDs")
    for field in ("status", "severity", "subtype"):
        check(Counter(item[field] for item in items) == Counter(data[field + "Counts"]),
              f"Inconsistent {field} counts")
    table = {r[0]: r[1:] for r in rows(report) if len(r) == 8 and r[0] in DECISIONS}
    check(["Total", "0", "0", "0", "1", "0", "2", "3"] in rows(report), "SQL severity totals")
    for item in items:
        key = item["id"]
        status = item["status"]
        expected = ["0", "0", "0", "1", "0", "0", "1"] if status == "Confirmed" else ["0"] * 5 + ["1", "1"]
        check(table.get(status) == expected, "Incorrect severity row for " + status)
        check(any(key in line and status in line for line in summary.splitlines()),
              "Missing or inconsistent summary status for " + key)
        detail = report.split("### " + key, 1)[1].split("\n### ", 1)[0]
        aliases = {"Confirmed": {"S1", "S2"}, "Potential": {"P1"}, "Insufficient Evidence": {"P2"}}
        check(aliases[status] <= set(re.findall(r"\b[SP]\d+\b", detail)), "Lost source reference for " + key)
        index = next(r for r in rows(report) if key in r[0])
        check(index[2:4] == [item["severity"], item["status"]], f"Index differs for {key}")
        check(item["confidence"] and f"findings.md#{key.lower()}" in summary, f"Missing {key}")
    check("Duplicate" in progress and "False Positive" in progress, "Decision omissions")
    print("Fern publication passed")


def iris(folder, require_checks):
    report, progress, ids = published(folder, "retest-report.md", "RETEST", 5, require_checks)
    check(["Total", "1", "1", "1", "1", "1", "5"] in rows(report), "Iris totals")
    for n, verdict in enumerate(VERDICTS, 1):
        key = f"RI-{n:03d}"
        entry = next(r for r in rows(progress) if r[0] == key)
        index = next(r for r in rows(report) if len(r) == 9 and r[1] == key)
        check(entry[2] in ids and entry[2] in index[0] and entry[1] == index[2], key)
        check(entry[5] == index[6] == verdict, key + " verdict")
        detail = report.split("### " + entry[2], 1)[1].split("\n### ", 1)[0]
        observed = [r[3] for r in rows(detail) if len(r) == 5 and re.fullmatch(r"L\d+", r[0])]
        expected = (["Pass"], ["Pass", "Fail"], ["Fail"], ["Fail"], ["Unknown"])[n - 1]
        check(verdict in detail and Counter(observed) == Counter(expected), key + " evidence")
        if verdict == "Regression Detected":
            check("R2" in detail, "Missing intervening verification")
        check(entry[3] == index[5] == ("Blocked" if n == 5 else "Assessed"), key + " state")
    print("Iris retest passed")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fern", type=Path, help="Fern SQL run directory")
    parser.add_argument("--iris", type=Path, help="Iris retest run directory")
    parser.add_argument("--require-checks", action="store_true",
                        help="Require a publication check marker even for older checkpoints")
    parser.add_argument("--copilot-manifest", type=Path, help="Optional installed Copilot Chat package.json")
    parser.add_argument("--review-register", type=Path, help="Check a completed scan-progress.md review table")
    args = parser.parse_args()
    repository(args.copilot_manifest)
    if args.review_register:
        review_register(read(args.review_register))
    if args.fern:
        fern(args.fern, args.require_checks)
    if args.iris:
        iris(args.iris, args.require_checks)
