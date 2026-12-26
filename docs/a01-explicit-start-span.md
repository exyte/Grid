# A01 · Explicit starts at the fixed edge

For a valid fixed-axis start `s` among `n` tracks and a positive span `w`,
keep the start and use `min(w, n - s)` tracks. This matches the rule for
an item with only its fixed coordinate specified. In row flow this clips
columns, and in column flow it clips rows. The growing span stays intact.

With three tracks, starting at 2 with span 2 now yields the inclusive
range `2...2`. Previously a fully specified start produced `2...3`, which
could trap when `reposition` sliced the track array. The regression guard
fails the test before an invalid slice and lets valid results proceed to
frame checks in both scroll and fill modes.

## Placement and risk

The fully specified candidate uses the same clipped rectangle for collision
detection, occupancy and output. Clipping is local to that candidate.
On collision the existing automatic placement path keeps the span capped
to the whole grid, since the original start no longer applies. Dense and
sparse search order is unchanged. The regression tests
cover both flows and packing modes. When two items request the last track
with span 2, the first occupies `2...2` and the second falls back to `0...1`
on the same line. A separate test checks that a span fitting exactly at
`1...2` stays intact. The tests do not render a SwiftUI view. Invalid
inputs and positioning policy are outside this change.

## macOS CI for [PR #51](https://github.com/exyte/Grid/pull/51)

Original base `0d7935931d415f03eacbcdf7aaab3158bac16943`. The [baseline commands](ci-baseline.md#reproduce)
run the full Grid scheme on an iPhone 17 simulator with iOS 26.2 and
Xcode 26.3. Counts below are XCTest methods.

| PR head | Passed | Failed | Skipped | Discovery gate | SwiftPM |
| --- | ---: | ---: | ---: | --- | --- |
| [RED · 8ce7776](https://github.com/exyte/Grid/actions/runs/51914579379/job/160507386884) | 5 | 7 | 0 | pass | pass |
| [A01 GREEN · 5d9d425](https://github.com/exyte/Grid/actions/runs/51915602346/job/160510681525) | 7 | 5 | 0 | pass | pass |

The two original `ExplicitStartSpanTests` methods changed from failed to passed.
`testExplicitStartClipsSpanLikePartialStartOnLastTrack` previously reported
four arrangement mismatches and `testPositioningOnLastTrack` reported four
out-of-bounds ranges. Both methods must be checked in the log because
the discovery gate requires only the ten original methods and zero skips.

On the original base `0d79359`, the full suite was red. All five original
arrangement methods passed
in both runs. The same five scroll positioning methods failed in both runs,
stages 1–3 in `PositionColumnScrollTest` and 1–2 in `PositionRowsScrollTest`.

After stacking A01 on A03 (`5b09162`), the [full run at 4bdd63d](https://github.com/exyte/Grid/actions/runs/51916852144/job/160514657948)
passed all 15 methods with zero skips. The discovery gate and SwiftPM
build passed. That run preceded the collision and exact-fit tests.
