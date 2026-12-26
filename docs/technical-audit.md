# ExyteGrid technical audit and regression backlog

26 December 2026 · [Audited master commit 8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0](https://github.com/exyte/Grid/commit/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0)

This preliminary audit covers source code and test fixtures. It changes no API, implementation, tests or CI.
The original XCTest suite, SwiftUI examples and performance measurements remain unexecuted in this audit.
The host lacked Swift and Xcode. Linked reports supply reproduction ideas. Their status alone cannot establish behavior at this revision.

## How the grid works

[GridBuilder](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/View/Inits/GridBuilder.swift#L12-L34) flattens content into
[GridElement](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/Models/GridElement.swift#L11-L34) values carrying an ID and an erased view.
[Grid.body](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/View/Grid.swift#L85-L145) measures padded cells with geometry readers, collects preferences
and feeds calculated frames and alignment guides back through state.
[Arrangement](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/GridLayoutMath/LayoutArranging.swift#L31-L79) places fully specified starts first, then partial starts,
then automatic items. Flow swaps the fixed and growing axes.
[Positioning](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/GridLayoutMath/LayoutPositioning.swift#L50-L110) sizes fixed-point, intrinsic and fractional tracks,
then computes frames. [Two optional caches](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/View/Grid.swift#L147-L200) store these results on iOS and tvOS.
The macOS path computes both directly.

## How to use this backlog

P0 covers baseline blockers and critical risks. P1 covers correctness and scaling. P2 covers follow-up investigations.
Severity describes impact if confirmed. Effort estimates in engineering days are S (up to 1), M (2–4), L (5–10) and XL (over 10).
Confidence refers to the evidence stated in each entry.

For each change, reproduce the failure on the recorded base, keep the failing test, make the smallest fix,
rerun the targeted test and full suite, then request independent review in a separate draft PR.
Record the SHA, toolchain, destination, configuration and results. If a hypothesis fails to reproduce, report that outcome.
For performance work, agree on a budget before optimization and compare repeated Release runs on the same device,
including median time, variation and allocations. Preserve the complete arrangement and frame results.

## Stage 1 — Establish the technical baseline

**P0 · High severity · M · High confidence from project files.**
The [shared scheme](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Grid.xcodeproj/xcshareddata/xcschemes/Grid.xcscheme#L25-L42) selects GridTests.
The [project](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Grid.xcodeproj/project.pbxproj#L455-L458) includes four files with ten test methods.
[ArrangingTest](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Tests/ArrangingTest.swift#L52-L110) covers sparse and dense rows plus two measurements.
[ArrangingWithStartsTest](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Tests/ArrangingWithStartsTest.swift#L57-L67) covers explicit starts.
The positioning files cover three scroll cases with [rows](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Tests/PositionColumnScrollTest.swift#L50-L55)
and two with [columns](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Tests/PositionRowsScrollTest.swift#L50-L55).

**Red.** On macOS, list destinations with `xcodebuild -project Grid.xcodeproj -scheme Grid -showdestinations`.
Run `xcodebuild test -project Grid.xcodeproj -scheme Grid -destination 'id=<simulator-UDID>'` using an available iOS simulator.
Archive the unmodified result, including build failures and skipped tests. Check discovery separately for SwiftPM.
[Package.swift](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Package.swift#L6-L22) declares only ExyteGrid, while [test imports](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Tests/ArrangingTest.swift#L12-L16) select Grid or GridMac.

**Green.** Establish a repeatable runner and account for all ten original methods, including pre-existing failures.
Keep infrastructure changes separate from fixture corrections and product changes.

### A02 — Measure the intended fixture

**P0 · High severity for measurement quality · S · High confidence from counting.**
[Fixture construction](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Tests/ArrangingTest.swift#L22-L50) creates 100 performance elements but enumerates seven ordinary elements.
Both measurements therefore receive seven items. This count provides no timing data.

**Red.** In a separate fixture test, assert that the task has 100 items and each has the intended seeded span.
**Green.** Enumerate the performance collection, rerun both measurements and label the corrected baseline separately.

### A03 — Check scroll reference frames

**P0 · High severity for baseline interpretation · M · Medium confidence pending CI.**
[Stage 1](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Tests/PositionColumnScrollTest.swift#L33-L68) expects the first cell at y = 23 with height 209.
A hand calculation using [span increases](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/GridLayoutMath/LayoutPositioning.swift#L127-L143) gives
162.5 + 18 and 106.5 + 74 points for the first two rows. At scale 1 the predicted first frame has y = 9
and height 181. Total height can still equal 490.

**Red.** Run all five positioning cases and compare each rectangle and total size.
**Green.** Derive expected geometry from the agreed sizing rule. Correct a stale fixture only with that evidence.
Track any engine defect separately and retain the failing case.

## Stage 2 — Product correctness after the baseline

### A01 — Bound a span when both starts are supplied

**P0 · Critical severity · S · High confidence in the static index trace.**
First candidate for a product fix. A runtime crash has yet to be reproduced.

```swift
ExyteGrid.Grid(tracks: 3, spacing: 0) {
    Text("A").gridStart(column: 2, row: 0).gridSpan(column: 2)
}
```

[Initial normalization](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/GridLayoutMath/LayoutArranging.swift#L40-L51) caps the span at the total track count.
[Full starts](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/GridLayoutMath/LayoutArranging.swift#L89-L118) skip the remaining-space cap used for
[partial starts](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/GridLayoutMath/LayoutArranging.swift#L139-L143). The [inclusive end](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/Models/ArrangedItem.swift#L32-L35)
is 3, leaving [positioning](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/GridLayoutMath/LayoutPositioning.swift#L124-L130) with a range of 2...3 for indices 0...2.

**Red.** Test arrangement alone for both flows. Before calling `reposition` in an integration test, guard that
every fixed range satisfies `0 <= start && start <= end && end < tracks.count`. On failure, call `XCTFail`
and return immediately. `XCTAssertLessThan` alone lets execution continue into the invalid slice.
Host the example and its column-flow transpose only after the boundary checks pass.
**Green.** Apply the agreed boundary rule consistently, preferably clipping to one remaining track here.
Verify both packing modes and both content modes through arrangement and positioning.

### A05 — Define invalid track input behavior

**P1 · High severity · M · High confidence in arithmetic risk.**
[Track creation](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/Models/GridTrack.swift#L44-L48) passes negative counts through to array construction.
[Fraction expansion](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/GridLayoutMath/LayoutPositioning.swift#L277-L295) can divide positive space by zero for `.fr(0)`,
then multiply infinity by zero.

**Red.** Exercise empty tracks, zero and negative weights, negative point sizes and zero bounds. Isolate trap cases.
**Green.** Document a consistent input policy and check finite coordinates and finite, nonnegative sizes for accepted inputs.

### A04 — Preserve fixed track widths

**P1 · High severity · M · High confidence from the sizing loop.**
With 300 points available, two [fixed tracks](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/README.md#L245-L248) of 50 each and a spanning item measured at 200,
[planned increases](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/GridLayoutMath/LayoutPositioning.swift#L127-L169) can grow both to 100.

**Red.** Assert that each fixed track stays at 50 using single-track probes in another row.
**Green.** Restrict growth to eligible tracks and check overflow behavior for point, fit and fractional combinations.

### A12 — Align total size with pixel boundaries

**P2 · Medium severity · S · High confidence in the rounding difference.**
[Cell edges](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/Extensions/CGRect%2BHashable.swift#L20-L27) use display scale.
[Totals](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/GridLayoutMath/LayoutPositioning.swift#L245-L255) round to whole points.
At 2x a 10.5-point track can end at 10.5 while its total rounds to 11. See [PR 40](https://github.com/exyte/Grid/pull/40).

**Red.** Compare adjacent edges and the final edge against total size at 1x, 2x and 3x with zero spacing.
**Green.** Apply an agreed pixel tolerance consistently and check for gaps and overlap.

## Stage 3 — SwiftUI behavior

### A06 — Preserve state across reordering

**P1 · High severity · M · High confidence in ID changes, medium in visible effects.**
[Data initializers](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/View/Inits/Grid%2BInits_Data.swift#L25-L32) pass a global index into
[ID construction](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/View/Inits/GridElement%2BasGridElements.swift#L12-L23).
A plain cell's ID can change when its model moves. See [issue 43](https://github.com/exyte/Grid/issues/43).

**Red.** Compare IDs for A,B then B,A and C,A,B with stable model IDs. Record focus, local state and appearance counts.
**Green.** Keep each model's identity stable and siblings distinct. Include multiple children per model and nested groups.

### A07 — Recover from small and unconstrained proposals

**P1 · High severity · L · Medium confidence from state transitions.**
[Grid](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/View/Grid.swift#L171-L208) switches fill calculations below 20 points to scroll sizing.
The [outer frame](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/View/Grid.swift#L140-L144) retains the fallback size without an explicit reset on normal proposals.
See [issue 14](https://github.com/exyte/Grid/issues/14) and [PR 41](https://github.com/exyte/Grid/pull/41).

**Red.** Resize one hosted grid through 10, 19, 20, 21 and 300 points, then test an external ScrollView.
**Green.** Respect explicit sizes, restore ordinary fill after resizing and verify both axes without repeated preference warnings.

### A08 — Isolate nested grids and refresh alignment

**P1 · High severity · L · Medium confidence from preference merging.**
[Preferences](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/Models/Preferences/GridPreference.swift#L20-L52) take the first available value for each field.
The environment record omits common alignment and display scale, both used during positioning.

**Red.** Reproduce [issue 16](https://github.com/exyte/Grid/issues/16) and [issue 20](https://github.com/exyte/Grid/issues/20). Change only common alignment for unequal cells.
**Green.** Verify independent parent and child spans, correct offsets after alignment changes and stable frames after resizing.
Include spacing and span examples from [44](https://github.com/exyte/Grid/issues/44), [45](https://github.com/exyte/Grid/issues/45) and [46](https://github.com/exyte/Grid/issues/46).

## Stage 4 — Measure before optimizing

### A09 — Reduce dense occupancy searches

**P1 · High severity · M · High confidence in worst-case complexity.**
[Dense search](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/GridLayoutMath/LayoutArranging.swift#L197-L215) restarts at zero.
[Array membership](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/GridLayoutMath/LayoutArranging.swift#L293-L310) scans occupied cells linearly.
For unit cells, each insertion can visit all earlier cells with progressively longer scans, giving cubic work overall.
See [issue 21](https://github.com/exyte/Grid/issues/21).

**Red.** Use row flow, four equal fractional columns, automatic starts and caches off. For each of 100, 500 and
1,000 items, compare dense and sparse packing on identical inputs. Run one all-1×1 fixture and one mixed fixture.
For each mixed fixture reset a 32-bit unsigned seed to 42. Before each item, compute
`seed = (1664525 * seed + 1013904223) mod 2^32`. Map the top two bits 00, 01, 10 and 11 to column × row spans
1×1, 2×1, 1×2 and 2×2 respectively (equal probability). Generate fixtures outside the timed section.

Separately, count individual index equality comparisons inside the baseline occupancy scan for dense unit spans.
With `i` cells occupied, successful probes cost `1 + ... + i` comparisons and the final miss costs `i`.
Assert the count across `n` insertions equals the sum of `i * (i + 1) / 2 + i` for `i` from 0 through `n - 1`.
This is a theoretical baseline for the current linear scan. Run the counter independently of wall-clock measurements.

**Green.** Compare indexed occupancy against the budget and verify identical placement, including conflicts and holes.

### A10 — Avoid repeated lookups and prefix scans

**P1 · High severity · L · High confidence from nested scans.**
[ID lookup](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/Models/LayoutArrangement.swift#L19-L21), [prefix sums](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/GridLayoutMath/LayoutPositioning.swift#L231-L238)
and [per-track filtering](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/GridLayoutMath/LayoutPositioning.swift#L263-L274) can each contribute quadratic work.

**Red.** Profile positioning alone at 100, 500, 1,000 and 5,000 items with increasing row counts.
**Green.** Compare precomputed offsets and ID indexes, preserving ordering, duplicate-ID handling and pixel-aligned frames.

### A11 — Measure cache retention and preference work

**P2 · Medium severity · M · Medium confidence pending profiling.**
[Cache entries](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/Cache/Cache.swift#L39-L93) hold complete tasks and results. The grid sets no explicit cost limit.
[Preference reduction](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/Models/Preferences/GridPreference.swift#L37-L40) concatenates arrays and calls the producer twice.

**Red.** Compare both cache modes on iOS across 100 resize and reorder cycles. Record hits, CPU, peak memory and retained views after dismissal.
**Green.** Change limits or reduction only for measured regressions. Verify equivalent frames and release of discarded content.

## Stage 5 — Maintainability and migration

### A13 — Check SDK and client compatibility

**P2 · Medium severity · M · Medium confidence from SDK-sensitive dependencies.**
[Preview extensions](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/View/Inits/ForEach%2BGridViewsContaining.swift#L50-L72) use underscored SwiftUI types.
[Container animation](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Sources/View/Grid.swift#L118-L123) can affect child transactions.
See [PR 42](https://github.com/exyte/Grid/pull/42), [issue 47](https://github.com/exyte/Grid/issues/47) and [PR 48](https://github.com/exyte/Grid/pull/48).

**Red.** Compile representative SwiftPM and CocoaPods clients in Debug and Release on stable and candidate Xcode versions.
Capture diagnostics, link results and a cell's independent animation.
**Green.** Resolve reproduced incompatibilities while retaining public builder overloads and client behavior.

### A14 — Evaluate a SwiftUI Layout backend

**P2 · High compatibility impact · XL · High confidence in platform constraints, uncertain performance benefit.**
[SwiftPM](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/Package.swift#L6-L12) and [CocoaPods](https://github.com/exyte/Grid/blob/8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0/ExyteGrid.podspec#L20-L24) support iOS 14, macOS 10.15 and tvOS 14.
[SwiftUI Layout](https://developer.apple.com/documentation/swiftui/layout) requires iOS 16, macOS 13 or tvOS 16 on these platforms.

**Red.** Build a parity suite around the existing public Grid, GridGroup, builders, data initializers and modifiers.
Include unspecified, zero, finite and infinite proposals, multiline text, RTL, Dynamic Type, nonzero origins, overlays,
backgrounds, nested scrolling, reordering and animation. Record differences with a prototype.

**Green.** Keep the legacy renderer on older systems and guard modern symbols for supported compilers and SDKs.
Share geometry inputs independent of AnyView. Evaluate LayoutValueKey for cell metadata and implement
`sizeThatFits` and `placeSubviews` behind the existing API. Require client compilation, frame and state parity,
and measured performance before rollout. Measure large collections separately because Layout alone provides no virtualization.
