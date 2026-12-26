# A10 positioning baseline

[Audit #50](https://github.com/exyte/Grid/pull/50) · [draft #61](https://github.com/exyte/Grid/pull/61) · base [#54](https://github.com/exyte/Grid/pull/54) `b56e3cdbc8c197bec450b12f598a5c749a3bcae5`.
The [harness](https://github.com/exyte/Grid/commit/444ba9f2e65b05836aa6990223311deb59201a9c) precedes the [runner](https://github.com/exyte/Grid/commit/f74d5d8d2d80b0f4d72ce60d21d60800b2d644c6).
No product edits or unmerged occupancy or track policy changes.

## Measured run

Both jobs checked out PR merge `bd84e7852211d91bbe4f01a2a89c5ed6bc206fbb`
for head `f74d5d8d2d80b0f4d72ce60d21d60800b2d644c6` and the base above.
macOS 15.8.3 arm64, Xcode 26.3 (17C529), Apple Swift 6.2.4.
[Debug](https://github.com/exyte/Grid/actions/runs/51927789866/job/160549665307)
passed 21/21, zero skipped, discovery gate and SwiftPM build passed.
[Release](https://github.com/exyte/Grid/actions/runs/51927789914/job/160549665413)
passed 4/4, zero skipped. [A09 pilot](https://github.com/exyte/Grid/actions/runs/51927789840)
was skipped.

[Raw CSV](a10-samples.csv) stores all 24 cases in execution order with five
nanosecond readings, median and unscaled median absolute deviation. All records
were independently checked against the A10 lines in the job log.
For rows/scroll/unit the median (MAD) in ms was 1.769 (0.076), 46.964 (2.156)
and 185.958 (30.302) at 100, 500 and 1000 items. Variability was substantial.
For example columns/scroll/unit at 1000 ranged from 181.849 to 630.617 ms.
Avoid drawing conclusions about axis speed or individual hotspots from this run.

## Reproduction of the original measured run

On macOS 15 with Xcode 26.3, iPhone 17 simulator and iOS 26.2, check out
`f74d5d8d2d80b0f4d72ce60d21d60800b2d644c6` and run

```sh
export DEVELOPER_DIR=/Applications/Xcode_26.3.app/Contents/Developer
bash scripts/a10.sh
```

[Original runner](https://github.com/exyte/Grid/blob/f74d5d8d2d80b0f4d72ce60d21d60800b2d644c6/scripts/a10.sh) uses fresh DerivedData, Release -O, ENABLE_TESTABILITY=YES,
SWIFT_ACTIVE_COMPILATION_CONDITIONS='$(inherited) A10_BENCH', serial XCTest,
360 s test allowance. It checks both compiler drivers and runs the two A09 correctness
methods, A10 oracle and A10 benchmark. No A09 benchmark flag. The 15-minute
[PR job](../.github/workflows/a10.yml) requires this same-repository head/base pair,
a matching file and `[A10-run]` in the title on opening, reopening or synchronizing.
Remove the marker before documentation updates. Debug includes the new required oracle only
in addition to all 20 existing tests.

SHA-256

```
db085471e07c469d26fa191faab0ec587b1ed0c56822b82fb76cc25c5e2899c1  Tests/A10Tests.swift
cd8310a64e15ecb98840024bb2402662262f05f5587c2a38621b1eaa2c456e41  scripts/a10.sh
91bacb983d8aab919bbf647398dfee98b485ea71901cd6ec75880d3cbcad5b26  scripts/check-a10.py
```

## Input and independent check

[Grid.swift](../Sources/View/Grid.swift) collects zero-origin GeometryReader sizes through
preferences, applies item or common alignment and passes corrected bounds, effective mode,
flow, tracks and display scale. It can substitute scroll below 20 pt and use a cache.
This experiment starts at [reposition](../Sources/GridLayoutMath/LayoutPositioning.swift)
with synthetic measured inputs. It excludes view construction, measurement, cache,
arrangement, and subsequent PositionedLayout lookups for view sizes and offsets.
Only the call sits between DispatchTime readings. One checked warm-up and five checked
calls per case reuse the same task. Fixed execution order and shared runner noise limit
comparisons. The raw samples describe this run only.

[Fixture](../Tests/A10Tests.swift) assigns integer IDs in placement order and reverses the
measurement order. Rows flow uses four columns. Columns flow transposes every coordinate
and dimension. Unit lines contain four cells. Every mixed block uses one full line and
two lines whose final item joins the fractional pair. No holes or overlaps. Growing
line counts for 100/500/1000 are 25/125/250 and 30/150/300 respectively.
No growing spans or spanning point tracks (A04). All inputs have positive finite
bounds and positive weights (A05). The 5000 case was omitted to bound CI cost.

With 170.25 pt available, pt(20), fit (maximum 30.25 on line zero, otherwise 24),
fr(1), fr(2) leave 120 pt split 40/80. All other measured fixed sizes are 18.
Scroll maxima alternate 12/16 pt, set by the first slot. Other items measure 3 pt less.
Top-leading, center, bottom-trailing and top-leading yield shifts 0/1.5/3/0,
retaining full line extent. Fill allocates 20 pt per line with no shift.
The oracle uses integer quarter-point edges and integer nearest-pixel rounding,
checking ordered IDs, every CGRect and whole-point total exactly at 1x/2x/3x
for 20 items and 2x for timed inputs. The fixed total is 170. No randomized Swift
hashes enter the expected output.

## Follow-up compatibility checks

The [current runner](../scripts/a10.sh) checks six exact Release methods once each,
their individual results, the overall result and counts, with zero failures and skips.
Debug requires the original 21 plus both cases below. The matrix, timer and original
CSV are unchanged. See [PR #61](https://github.com/exyte/Grid/pull/61) for the
verification jobs and raw verification data. These runs validate the gate only.

- First matches and measurement order. This records existing behavior without
  promising duplicate ID support. Intrinsic sizing uses each arranged ID's first
  measurement, including nil. The unmatched arrangement contributes no measurement.
  Expected column widths are 20/30/40, row heights 32/16/18/0. Output follows
  measurement order, skipping the unplaced measurement. Each duplicate uses the
  first arranged cell and its own element, height and alignment. Centering 12 in
  32 shifts by 10, bottom-aligning 24 shifts by 8. Two unequal same-hash keys
  retain distinct frames. Int8(7) and Int(7) match through AnyHashable.
- Intrinsic span. Two 10 pt fit probes and a 60 pt span with 100 pt available
  give two 30 pt columns. Neither point-track growth nor invalid weights are involved.

## Next experiments, in order

1. Index the first arranged and measured occurrence per GridElement within one call.
   Preserve input iteration, missing-item behavior, and optional AnyHashable equality
   including nil. Both subscripts currently select the first match. Never overwrite
   with the last, trap on duplicate keys, iterate a dictionary for output or use
   hashValue alone. Keep the duplicate, nil, missing and colliding ID probes
   when comparing to the unchanged version. Unique benchmark IDs establish
   no duplicate policy. Check memory cost and short inputs.
2. Collect intrinsic single-track maxima in one ordered traversal per dimension.
   Preserve span exclusions, first measured match, empty defaults, and span group order.
   Keep A04 point-track and A05 invalid-input decisions separate.
3. Cache growing scroll and fixed start offsets with the same left-to-right CGFloat
   additions. Keep local range sums. Prefix subtraction can lose precision and change
   a half-pixel decision. Preserve alignment before edge rounding, whole-point totals,
   and fill's multiply/divide order. Add non-binary sizes and near-tie tests first.

These are hypotheses from the code. Whole-call timings cannot apportion cost among
scans, span grouping and allocations. In a separate product change, freeze the selected
base after A04/A05 review, run identical fixtures on both revisions in one runner job,
alternate order, check every frame and total before comparing per-case median/MAD,
and keep both revisions, logs and raw samples. Rebaseline if the track policy changes.
