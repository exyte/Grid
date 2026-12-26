"""Verify expanded A09 XCTest records in execution order. Emit integer ns."""
import argparse
import re
from statistics import median

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--selective", action="store_true")
parser.add_argument("log")
args = parser.parse_args()
if args.selective:
    sizes = (25, 50, 100, 249, 250, 251, 300, 500)
    fixtures = ((42, "unit"), (941, "mixed"))
else:
    sizes = (10, 25, 50, 100, 250, 500)
    fixtures = ((42, "unit"), (42, "mixed"), (2026, "mixed"))

with open(args.log, encoding="utf-8", errors="replace") as log:
    records = (line.rstrip() for line in log if line.startswith(("A09 ", "Placement ")))

    def expect(pattern):
        line = next(records, None)
        match = re.fullmatch(pattern, line or "")
        if not match:
            raise SystemExit(f"Expected {pattern}, got {line}")
        return match

    for count in sizes:
        for seed, workload in fixtures:
            for packing in ("sparse", "dense"):
                case = f"seed={seed} n={count} workload={workload} packing={packing}"
                samples = [int(expect(fr"A09 sample {case} index={i} ns=(\d+)")[1])
                           for i in range(5)]
                expect(fr"Placement grid {case} 4 [1-9]\d*")
                for item in range(count):
                    expect(fr"Placement item {item} \d+ \d+ \d+ \d+")
                center = median(samples)
                mad = median(abs(ns - center) for ns in samples)
                expect(f"A09 summary {case} median_ns={center} mad_ns={mad}")
                print("Sweep row", count, seed, workload, packing, *samples, center, mad)

    if next(records, None) is not None:
        raise SystemExit("Unexpected extra record")
