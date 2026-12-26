"""Reject incomplete or repeated records and emit auditable nanoseconds."""
import csv
import itertools
import json
from statistics import median
import sys

expected = set(itertools.product([100, 500, 1000], ["rows", "columns"],
                                 ["scroll", "fill"], ["unit", "mixed"]))
writer = csv.writer(sys.stdout, lineterminator="\n")
writer.writerow("n flow mode shape rows columns ns1 ns2 ns3 ns4 ns5 median_ns mad_ns".split())
with open(sys.argv[1]) as log:
    for line in log:
        if not line.startswith("A10 "):
            continue
        _, count, flow, mode, shape, rows, columns, raw = line.split(maxsplit=7)
        n = int(count)
        expected.remove((n, flow, mode, shape))
        lines = n // 4 if shape == "unit" else 3 * n // 10
        if (int(rows), int(columns)) != ((lines, 4) if flow == "rows" else (4, lines)):
            raise ValueError(line)
        values = json.loads(raw)
        if type(values) != list or len(values) != 5 or any(type(v) != int or v <= 0 for v in values):
            raise ValueError(line)
        center = median(values)
        writer.writerow([n, flow, mode, shape, rows, columns, *values, center,
                         median(abs(x - center) for x in values)])
if expected:
    raise ValueError(f"Missing cases {expected}")
