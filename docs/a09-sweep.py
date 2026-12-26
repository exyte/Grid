"""Recheck all A09 sweep medians and print paired candidate minus array deltas in µs."""
import argparse
import csv
from pathlib import Path
from statistics import median


def require(condition, context):
    if not condition:
        raise SystemExit(f"Invalid sweep record: {context}")


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--selective", action="store_true")
args = parser.parse_args()
if args.selective:
    sizes = (25, 50, 100, 249, 250, 251, 300, 500)
    fixtures = ((42, "unit"), (941, "mixed"))
    filename = "a09-selective.csv"
else:
    sizes = (10, 25, 50, 100, 250, 500)
    fixtures = ((42, "unit"), (42, "mixed"), (2026, "mixed"))
    filename = "a09-sweep.csv"

cases = [(str(n), str(seed), workload, packing)
         for n in sizes
         for seed, workload in fixtures
         for packing in ("sparse", "dense")]
orders = ("ABBA", "BAAB")
times = {}
with Path(__file__).with_name(filename).open() as source:
    rows = csv.reader(source)
    next(rows)
    for order in orders:
        for trial, variant in enumerate(order):
            for case in cases:
                row = next(rows, [])
                require(len(row) == 14 and row[:7] == [order, str(trial), variant, *case], row)
                values = list(map(int, row[7:12]))
                center = median(values)
                mad = median(abs(value - center) for value in values)
                require(min(values) > 0 and [str(center), str(mad)] == row[12:], row)
                times[order, trial, case] = center
    require(next(rows, None) is None, "extra rows")

print("| n | seed | workload | packing | 1 AB | 1 BA | 2 BA | 2 AB | above budget |")
print("|---:|---:|---|---|---:|---:|---:|---:|---:|")
for case in cases:
    changes = []
    breaches = 0
    for order in orders:
        for start in (0, 2):
            a, b = sorted((start, start + 1), key=lambda i: order[i])
            base = times[order, a, case]
            delta = times[order, b, case] - base
            changes.append(f"{delta / 1000:+.3f}")
            if delta > 100000 or (5 * delta > base and delta > 50000):
                breaches += 1
    checked = (int(case[0]) < 250 or case[3] == "sparse") if args.selective else int(case[0]) <= 100
    count = str(breaches) if checked else "–"
    print("| " + " | ".join((*case, *changes, count)) + " |")
