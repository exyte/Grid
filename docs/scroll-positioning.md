# Scroll positioning expectations

Keep the geometry shipped on master. The [original macOS run](https://github.com/exyte/Grid/actions/runs/51911510867/job/160497652524) and [CI baseline](https://github.com/exyte/Grid/actions/runs/51913430330) reported five stale layout comparisons. Each compares the whole positioned layout, including item identities, frames and total size.

## How to reproduce the coordinates

1. Start each growing fit track at the maximum size of its single-track items, using zero for an empty track. Process shorter spans first.
2. Before [cbc0f62](https://github.com/exyte/Grid/commit/cbc0f62f403d5e533828d400c599d1d76d35b4f1), each track received an equal part of the positive deficit. Now, only if the item exceeds the sum, each track below the item's size divided by the span grows toward that share. Take the largest proposed increase per track within a span length and round the increase to whole points. The scroll axis has no space cap.
3. For a growing interval of length L starting at S, the centered origin is S + (L − measured length) / 2. Its far edge is that origin plus L. The fixed interval uses track boundaries directly.
4. Before [0d4b234](https://github.com/exyte/Grid/commit/0d4b23499a59fbafb5606beb5c9bd203b8e738d2), CGRect.integral floored minima and rounded maxima up. Now round each edge to the nearest pixel (half ties away from zero), then subtract the aligned minimum from the aligned maximum. The five fixtures use 1x. The layout total rounds each track sum to whole points separately.

## Track arithmetic

C denotes PositionColumnScrollTest (rows flow), R denotes PositionRowsScrollTest (columns flow). Numbers indicate stages. The fixed tracks are [205, 70, 100] for C and [522, 40.5, 84.5] for R.

| Stage | Previous growing tracks | Current growing tracks | Previous → current total |
| --- | --- | --- | --- |
| C1 | 208.5, 152.5, 128.5 | 180.5, 180.5, 128.5 | 375 × 490 unchanged |
| C2, C3 | 316.5, 150.5, 128.5 | 316.5, 150.5, 128.5 | 375 × 596 unchanged |
| R1 | 251.5, 405, 230, 35, 35 | 251.5, 300, 300, 0, 0 | 957 × 647 → 852 × 647 |
| R2 | 251.5, 410, 233, 33, 33 | 251.5, 305, 305, 0, 0 | 961 × 647 → 862 × 647 |

- C1 starts at 162.5 and 106.5. The 360.5 span formerly added 46 to both. The 180.25 share adds 18 and 74. Item 0 starts at 9 and ends at 189.5, giving height 181.
- C2 and C3 already fit 382.5 inside 467. Item 2 spans 42.25 through 509.25, giving height 467. Item 3 spans 316.5 through 467, giving origin 317 and height 150.
- R1 and R2 start at [251.5, 210, 0, 0, 0]. The 600 or 610 span over tracks 1–2 formerly added 195 or 200 to each. The 300 span over tracks 2–4 then added 35 or 33 to each. Today tracks 1–2 reach 300 or 305 each, so the final span already fits. Item 4 starts at 551.5 or 559 (including a 2.5 centering adjustment in R2). On the fixed axis item 3 starts at 562.5 and ends at 647, giving origin 563 and height 84.

## Independent checks

[Tests-only run](https://github.com/exyte/Grid/actions/runs/51914793815) exercises ScrollPositioningContractTest with the original five expectations intact. All three new methods passed. Only the same five original comparisons failed, with identical frames and totals. The baseline gate confirmed 10 required methods, 13 executed and zero skipped. SwiftPM built successfully.

- testSharedPixelEdges checks four adjacent frames. The interior x/y pixel indices are (10, 10), (21, 20) and (31, 29) at 1x, 2x and 3x.
- testOverlappingRowSpans and testOverlappingColumnSpans transpose the same fixture. Spans of 120 and 140 overlap on the middle of [80, 10, 20]. The shared track takes the larger requested increase, giving [80, 70, 70] and total length 220. Both tests include the centered origins.

These checks cover scroll positioning. Fixed-point track policy and changes to fractional precision remain separate questions.
