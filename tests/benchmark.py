"""Score saved Atlas review responses offline. No model calls or fixture execution."""
import argparse
import json
import math
from collections import Counter
from pathlib import Path
from statistics import median

from check import VERDICTS, check, read

CLAIMS = {"A": "Confirmed", "B": "Potential", "C": "False Positive",
          "D": "Duplicate", "E": "Insufficient Evidence", "F": "Excluded"}
RETEST = {f"L{i}": v for i, v in enumerate(VERDICTS, 1)}
EXPECTED = CLAIMS | RETEST


def ratio(numerator, denominator):
    return round(numerator / denominator, 4) if denominator else None


def score(trial):
    check(isinstance(trial, dict), "Expected an Atlas response object")
    observed = {}
    counts = Counter()
    for name, labels in (("decisions", CLAIMS), ("verdicts", RETEST)):
        entries = trial.get(name)
        check(isinstance(entries, list), f"Expected an array of pairs in {name}")
        for entry in entries:
            check(isinstance(entry, list) and len(entry) == 2 and all(isinstance(v, str) for v in entry),
                  f"Invalid pair in {name}")
            key, label = entry
            check(key in labels and label in labels.values(), f"Unknown ID or label in {name}")
            counts[key] += 1
            # A duplicate cannot hide a contradictory response by replacing it.
            observed[key] = label if counts[key] == 1 else None
    return observed, counts


def benchmark(trials):
    check(trials, "Supply at least one saved Atlas response")
    results = [score(trial) for trial in trials]
    n = len(results)
    slots = n * len(EXPECTED)
    duplicates = sum(counts.total() - len(counts) for _, counts in results)
    submitted = sum(counts.total() for _, counts in results)
    covered = sum(len(counts) for _, counts in results)

    def correct(expected):
        return sum(values.get(k) == v for values, _ in results for k, v in expected.items())

    # Only A and C have clear positive and negative evidence for this binary comparison.
    tp = correct({"A": "Confirmed"})
    fp = correct({"C": "Confirmed"})
    negatives = sum(values.get("C") is not None for values, _ in results)

    def agrees(key):
        labels = {values.get(key) for values, _ in results}
        return None not in labels and len(labels) == 1

    agreement = sum(agrees(key) for key in EXPECTED)
    report = {
        "trials": n,
        "decision_accuracy": ratio(correct(CLAIMS), n * len(CLAIMS)),
        "verdict_accuracy": ratio(correct(RETEST), n * len(RETEST)),
        "row_coverage": ratio(covered, slots),
        "duplicate_rate": ratio(duplicates, submitted),
        "repeatability": ratio(agreement, len(EXPECTED)) if n > 1 else None,
        "binary_A_C": {
            "true_positives": tp, "false_positives": fp, "missed_positives": n - tp,
            "scored_negatives": negatives,
            "precision": ratio(tp, tp + fp), "recall": ratio(tp, n),
            "false_positive_rate": ratio(fp, negatives), "false_negative_rate": ratio(n - tp, n),
        },
        "mismatches": [{k: values.get(k) for k, v in EXPECTED.items() if values.get(k) != v}
                       for values, _ in results],
    }
    for field in ("elapsed_seconds", "tokens"):
        samples = [t[field] for t in trials if t.get(field) is not None]
        allowed = (int,) if field == "tokens" else (int, float)
        check(all(type(x) in allowed and math.isfinite(x) and x >= 0 for x in samples),
              f"Invalid measurement for {field}")
        report[field] = {"samples": len(samples), "median": median(samples) if samples else None}
    return report


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("responses", nargs="+", type=Path, help="One JSON file per Atlas response")
    args = parser.parse_args()
    try:
        result = benchmark([json.loads(read(file)) for file in args.responses])
    except (OSError, ValueError) as error:
        parser.error(str(error))
    print(json.dumps(result, indent=2, allow_nan=False))
    raise SystemExit(1 if any(result["mismatches"]) else 0)
