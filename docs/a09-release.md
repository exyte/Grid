# A09 arrangement baseline

Start with unmodified Grid from A02 `b2c0ca2dcc8d520102961f3f9612afcd44148361`
(includes A01 and A03). See the A09 draft PR description for CI runs and raw measurements. Preserve
the same tests and runner when changing the implementation. Record both
actual tested SHAs, run links, raw artifacts, median and MAD per case here
before claiming an improvement. The [A02 Debug samples](arrangement-benchmarks.md)
use another workload and build mode and are excluded.

## Correctness first

Run the [full Debug gate](ci-baseline.md#reproduce) unchanged. Expect the
18 A02 methods plus A09Tests/testAutomatic and A09Tests/testStartsAndCollisions,
zero skips. Verify both new names in the tree. Before editing Grid, also run
the Release oracle below on that base and investigate any difference.

For rows and columns, sparse and dense, compare 24 automatic placements
against a test-only frozen array scan. Sparse resumes at the last successful
origin, dense at zero. The seven-element hand-worked case expects input IDs
1,3,4,5,0,2,6 in output order after clipping and collision fallback.
The colliding ID 2 must retain its place between automatic IDs 0 and 6.
The first two growing tracks are full before ID 6 lands at (0,2) in
fixed/growing coordinates for either packing. Compare
grid counts and every numeric ID and inclusive start/end pair without
sorting. Check identity by UUID only within each task, plus bounds, coverage
of IDs and disjoint cells. Never regenerate expectations from a candidate.

## Reproduce

On macOS 15 with Python 3, jq and the same simulator as the Debug gate, from repo root:

```bash
export DEVELOPER_DIR=/Applications/Xcode_26.3.app/Contents/Developer
bash scripts/a09.sh oracle
bash scripts/a09.sh pilot
```

The runner uses a fresh DerivedData directory outside the uploaded results. It requests Release with testability and A09_BENCH, checks
settings and Swift driver output for -O and verifies XCTest counts.
Only the small oracle is part of ordinary Debug CI. Pilot adds 100 and
500 items in row flow, four tracks, automatic starts, sparse then dense.
Unit always uses 1x1. Mixed restarts UInt32 at 42 per task and selects
[1x1, 2x1, 1x2, 2x2] by the top two bits after each wrapping
`seed = seed &* 1664525 &+ 1013904223` update.

One warmup and five individual calls per case. Task creation, assertions,
output comparison against warmup and logging are outside each monotonic
interval. Keep all five ns samples in execution order. MAD is the median
absolute deviation from their median, unscaled. No time-based assertion.
To recheck an artifact, run `python3 scripts/check-a09.py pilot PATH/TO/xctest.log`
on the original pilot log. A combined Actions log can include echoed
summaries and timestamps. Each case requires indices 0 through 4 exactly
once and one summary. Pilot requires 40 samples and 8 summaries, large
requires 20 and 4. The checker recomputes both medians in integer ns,
without converting to rounded display units. To test rejection, duplicate
or remove one sample or summary in a copy, or change median_ns or mad_ns
by one. Each edit must produce a nonzero exit status.

Only after a successful pilot with ample headroom, allow a separate manual
`bash scripts/a09.sh large` (1000 only, A09_LARGE). Budget at least 8x
the 500 dense time plus margin for this cubic scan. Omit if projected
total approaches the 180s XCTest method timeout. A timeout invalidates
the run and is a resource limit, not a regression measurement.

## Why measure

For automatic unit spans after k placements, dense retries k occupied
origins. Array membership tests need 1 through k element comparisons,
then k more for the free cell. Sparse retries only the previous origin
(the last array member), then checks the free cell, costing 2k.
Summing k from 0 to n−1 gives the following exact source-level counts.
These exclude other work and do not predict mixed timings.

| n | Dense n(n−1)(n+4)/6 | Sparse n(n−1) |
| ---: | ---: | ---: |
| 100 | 171,600 | 9,900 |
| 500 | 20,958,000 | 249,500 |
| 1000 | 167,166,000 | 999,000 |

## Opt-in workflow

[A09 Release pilot](../.github/workflows/a09.yml) runs on one macos-15
runner (25 min cap) for PR heads starting with `test/a09-` or `perf/`
and on manual dispatch. It runs oracle before pilot. The 1000 case
stays manual via the script. Download the a09-release artifact within
seven days for the environment, settings, driver lines, xctest.log,
summary JSON and Grid.xcresult from each invocation, as available.
The independent Debug gate requires all 20 named tests and zero skips.

See [paired evidence and follow-up criteria](a09-paired.md) for PR #56.

See [small-grid follow-up](a09-sweep.md) for the two-host experiment, raw CSV and unresolved small-input risks.

The [selective candidate](a09-selective.md) supersedes unconditional Set. Review the 249-item array risk before adoption.
