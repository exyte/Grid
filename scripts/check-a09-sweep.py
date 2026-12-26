"""Verify expanded A09 XCTest records in execution order. Emit integer ns."""
import re
import sys
from statistics import median

with open(sys.argv[1], encoding="utf-8", errors="replace") as log:
    records = (line.rstrip() for line in log if line.startswith(("A09 ", "Placement ")))

    def expect(pattern):
        line = next(records, None)
        match = re.fullmatch(pattern, line or "")
        if not match:
            raise SystemExit(f"Expected {pattern}, got {line}")
        return match

    for count in (10, 25, 50, 100, 250, 500):
        for seed, workload in ((42, "unit"), (42, "mixed"), (2026, "mixed")):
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
