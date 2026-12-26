# A09 paired Release evidence, PR #56

Stacked on #54 at b56e3cdbc8c197bec450b12f598a5c749a3bcae5. Product commit 9c95ee5f370d68f5ab1bbbb3082d3af4109ce7f8 uses Set<GridIndex> only for membership and insertion. The three arrangement phases still append to ordered arrays. Search, packing, clipping, collision fallback and public API are unchanged. Expected constant-time cell membership removes the linear scan. Dense placement still retries earlier origins and hashing can cost more on small grids.

The independent Debug gate and A09 Release pilot are unchanged. The additional read-only PR job checks out the pinned base (A) and exact PR head (B) on one macOS 15 runner. It checks harness identity, runs both Release oracles, then the unchanged pilot in AB and BA order with fresh DerivedData. Each case uses one warmup and five samples. The checker recomputes median and unscaled MAD from integer ns. No timing threshold. After timing, a temporary identical diagnostic in each checkout prints dimensions and ordered numeric IDs with inclusive start/end coordinates for all eight pilot cases. It restores the test source on exit.

## Verification

Head cd6f19517acdd0ad490bab8c4cdf37931443f791. The standard jobs tested merge b8a3cc6dfaea06bb48b9f54efbb5ff91094f3522, verified to have the same tree as head.

- [Debug](https://github.com/exyte/Grid/actions/runs/51921305293) passed all 20 required tests with zero skips, plus swift build. [Artifact](https://github.com/exyte/Grid/actions/runs/51921305293/artifacts/17901608565)
- [Standard Release](https://github.com/exyte/Grid/actions/runs/51921305316) passed oracle 2/2 and pilot 3/3 with -O. These 40 samples are excluded from comparisons. [Artifact](https://github.com/exyte/Grid/actions/runs/51921305316/artifacts/17901123738)
- [Paired Release](https://github.com/exyte/Grid/actions/runs/51921305402) passed both oracles and all four pilots on arm64 macOS 15.8.3, Xcode 26.3, Swift 6.2.4, iPhone 17 iOS 26.2 (23C54). Both modules used -O and testability. All 8 grids and 2,400 ordered placements matched. [Artifact, seven-day retention](https://github.com/exyte/Grid/actions/runs/51921305402/artifacts/17902646889)

## Same-runner results

Median ± MAD in ns, five calls per cell. A/B above 1 means the Set was faster. Each order is reported separately. A is the array and B is the Set.

|Case|AB A|AB B|A/B|BA A|BA B|A/B|
|---|---:|---:|---:|---:|---:|---:|
|100 unit sparse|48709 ± 626|77625 ± 19625|0.63×|104958 ± 8250|55916 ± 1291|1.88×|
|100 unit dense|543625 ± 54208|591375 ± 9500|0.92×|480792 ± 11542|887167 ± 380709|0.54×|
|100 mixed sparse|76750 ± 708|92916 ± 8124|0.83×|78084 ± 541|84292 ± 2501|0.93×|
|100 mixed dense|2106417 ± 667666|1000625 ± 8208|2.11×|2541333 ± 467083|1298084 ± 299125|1.96×|
|500 unit sparse|835875 ± 108709|383417 ± 107042|2.18×|387958 ± 39083|500500 ± 113833|0.78×|
|500 unit dense|32677459 ± 8391293|26663916 ± 7025458|1.23×|64565125 ± 6072084|18655791 ± 538750|3.46×|
|500 mixed sparse|1621083 ± 193542|584792 ± 32750|2.77×|1302750 ± 249959|481792 ± 19708|2.70×|
|500 mixed dense|109129667 ± 7817375|51716208 ± 21036625|2.11×|217404000 ± 44864917|39926750 ± 2426333|5.45×|

## Tradeoffs and investigation

Mixed dense at 500 improved in both orders, with substantial variability even on one host. The baseline median nearly doubled between orders. Unit sparse reversed direction at both sizes. There is no general speedup claim.

At 100 mixed sparse, B took 16.166 µs and 6.208 µs longer by median. Eight of ten B samples exceeded the slowest A sample. At 100 unit dense, B took 47.750 µs and 406.375 µs longer. BA was noisy (one 4.936 ms B sample and MAD 0.381 ms), but the AB median also regressed. All samples are retained.

A separate source-level replay of the fixture and row scan matched the ordered coordinates. Counting one membership probe per examined cell until collision, and one insertion per covered cell, 100 mixed sparse needs 460 probes and 228 inserts versus 52,442 array equality checks. Unit dense at 100 needs 5,050 probes and 100 inserts versus 171,600 comparisons. At 500 mixed dense the corresponding counts are 248,471 probes, 1,157 inserts and 95,075,308 comparisons. Hashing two integers and growing the table can outweigh short contiguous scans. These are operation counts, not a CPU profile. Memory overhead is unmeasured. No capacity tuning or search changes included. Review the small-grid costs before adoption. Timings cover automatic row placement on a simulator, with five observations per order and no 1,000-item run.

<details>
<summary>All 160 paired samples in ns, indices 0 through 4 in execution order</summary>

```
100 unit sparse
AB A 74000 51083 48291 48709 48083
AB B 100000 57667 78500 77625 58000
BA B 85958 55916 54625 54875 57459
BA A 168959 113208 104958 101167 92083
100 unit dense
AB A 510792 543625 939958 667791 489417
AB B 591375 585083 653709 600875 542125
BA B 887167 1207167 502000 506458 4936333
BA A 568875 587209 472333 469250 480792
100 mixed sparse
AB A 77459 76750 82333 76500 76042
AB B 123083 103333 85916 92916 84792
BA B 92625 87500 84292 84042 81791
BA A 84125 77958 78084 78625 77000
100 mixed dense
AB A 2106417 2774083 2778083 1316542 1529042
AB B 1276042 2258167 1000625 997750 992417
BA B 1298084 998959 1021209 2063167 2211792
BA A 2668291 1417291 2074250 3419416 2541333
500 unit sparse
AB A 835875 355417 940958 727166 951708
AB B 383417 659750 586875 338209 276375
BA B 500500 614333 583583 304334 295375
BA A 363125 348875 387958 955042 791375
500 unit dense
AB A 24362375 45546292 24286166 55316792 32677459
AB B 25932542 26663916 88970625 37492166 19638458
BA B 18655791 24598791 18117041 16233125 18989042
BA A 67639041 49163500 91679333 58493041 64565125
500 mixed sparse
AB A 1621083 1814625 1278750 1732209 897750
AB B 782833 617542 476416 571500 584792
BA B 475750 462084 481792 558417 1306334
BA A 3033209 2784500 1302750 1052791 1092292
500 mixed dense
AB A 84829500 101312292 110472125 109129667 177417458
AB B 30679583 157429625 51716208 43397667 147819750
BA B 39626792 39926750 70290708 59923750 37500417
BA A 198601333 217404000 267670709 142793167 262268917
```
</details>

## Reproduction and integrity

Use [the pilot instructions](a09-release.md) and the exact [paired workflow](https://github.com/exyte/Grid/blob/cd6f19517acdd0ad490bab8c4cdf37931443f791/.github/workflows/a09-paired.yml).
Image macos-15-arm64 20261215.0602.1, OS build 24H241, Xcode build 17C529.
Release with ENABLE_TESTABILITY=YES, SWIFT_ACTIVE_COMPILATION_CONDITIONS='$(inherited) A09_BENCH', parallel testing disabled.
Run oracle in A and B, pilot in A B B A, then bash scripts/a09-placements.sh from B in both disposable clean CI checkouts.
For each original pilot xctest.log, run python3 scripts/check-a09.py pilot with the log path.
For each diagnostic.log, run `grep '^Placement ' diagnostic.log | shasum -a 256`.
Both streams extracted independently from the job log after stripping timestamps are identical
(2,408 lines, 70,291 UTF-8 bytes including final LF, SHA-256 `ce12323fb93040fc935557f785a3a97bf32b5e69606eeb713260ce16c613fa3e`).
The workflow also diffed the original files. No ordering normalization.

Job links and SHA-256 digests of uploaded archives from the corresponding job logs

- [Debug](https://github.com/exyte/Grid/actions/runs/51921305293/job/160528925414) `b7d936f639257527e631a50e7dd17f602b062680115669692a7678f39c173ea7`
- [Release](https://github.com/exyte/Grid/actions/runs/51921305316/job/160528925491) `af4025d14357770f3332780fdaa81ddaa6ae5ba9ec76d352781f13d7a997a97b`
- [Paired](https://github.com/exyte/Grid/actions/runs/51921305402/job/160528925401) `9804c1b424dc53ba69e092bd446b5a02fb50bd296979e2aaf5d9abd11c47c64f`

## Decision rule declared before the follow-up

For typical sizes through 100, flag a median increase above 100,000 ns, or above both 20% and 50,000 ns.
Apply this separately to each size, fixture, seed and packing. Treat a breach as reproducible if it
occurs in both orders on both independent hosts. Report partial breaches and inconsistent direction
as uncertainty. No timing assertions in CI. Seek to avoid even smaller repeatable losses.
Use fresh processes in ABBA and BAAB order with comparisons only within each adjacent pair.
