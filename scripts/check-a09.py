"""Validate the original xctest.log, before any CI summary echo."""
import argparse
import re
from itertools import product
from statistics import median

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("mode", choices=["pilot", "large"])
parser.add_argument("log", type=argparse.FileType(encoding="utf-8", errors="replace"))
args = parser.parse_args()
sizes = [100, 500] if args.mode == "pilot" else [1000]
cases = [f"n={n} workload={w} packing={p}"
         for n, w, p in product(sizes, ["unit", "mixed"], ["sparse", "dense"])]
samples = {case: {} for case in cases}
summaries = {}

for number, line in enumerate(args.log, 1):
    line = line.strip()
    if not line.startswith("A09 "):
        continue
    sample = re.fullmatch(r"A09 sample (.+) index=([0-4]) ns=([0-9]+)", line)
    summary = re.fullmatch(r"A09 summary (.+) median_ns=([0-9]+) mad_ns=([0-9]+)", line)
    if sample and sample[1] in samples and sample[2] not in samples[sample[1]]:
        samples[sample[1]][sample[2]] = int(sample[3])
    elif summary and summary[1] in samples and summary[1] not in summaries:
        summaries[summary[1]] = (int(summary[2]), int(summary[3]))
    else:
        raise SystemExit(f"Unexpected or duplicate A09 record at line {number}: {line}")

for case, indexed in samples.items():
    if len(indexed) != 5 or case not in summaries:
        raise SystemExit(f"Incomplete {case}: indices {list(indexed)}, summary {summaries.get(case)}")
    # Both medians select the middle of five integer nanosecond values.
    center = median(indexed.values())
    expected = (center, median(abs(ns - center) for ns in indexed.values()))
    if summaries[case] != expected:
        raise SystemExit(f"{case}: expected median/MAD (ns) {expected}, got {summaries[case]}")

print(f"Verified {5 * len(cases)} unique samples and {len(cases)} median/MAD pairs in ns")
