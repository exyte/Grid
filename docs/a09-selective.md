# Selective occupancy, PR #56

Unconditional Set was rejected after the [original study](a09-paired.md)
and [small-grid follow-up](a09-sweep.md). Even when absolute cost was low,
100 unit dense was slower in all six original standard pairs and three of
four expanded pairs. At 250 and 500 all 24 dense comparisons in the expanded
study favored Set. Use 250 input items as a conservative lower bound for dense
only. This is not an estimate of the exact crossover. Choose once before the
three placement phases. Sparse tasks and smaller dense tasks retain the array.

Before the selective sweep, keep the [existing rule](a09-paired.md#decision-rule-declared-before-the-follow-up)
for small inputs and apply it to all other array cases as well. Flag each
median increase above 100 µs or above both 50 µs and 20%. Report all partial
breaches. A breach in both orders on both hosts for one case blocks acceptance.
Check whether dense scaling persists separately. No timing assertions in CI.

Two hosts only, adjacent AB and BA pairs on each, with the second host starting
in BA. Keep one warmup and five measurements, using unit spans and an unseen
mixed seed of 941 at 25, 50, 100, 249, 250, 251, 300 and 500 items. Compare
against the original array. The two 20-minute job limits and four fresh builds
per host leave uncertain headroom for a third variant. Keep the older
unconditional Set data separate.

## Findings

**Leave in draft.** No case breached all four pairs, but at 249 unit dense
the array path breached in three of four, including both orders on host 2.
Its BA medians were 3.800 ms for A and 4.434 ms for B. In AB they were
3.636 and 4.725 ms, with MAD of 0.135 and 0.156 ms. This last difference
is large compared with within-trial variation. Host 1 showed +0.435 and
−0.054 ms with much larger dispersion. The data do not establish parity.

- Through 100 there was one breach in 48 comparisons (100 mixed dense on
  host 1 AB). At 100 unit dense neither host exceeded the budget, although
  both host 2 comparisons slowed. Sparse breached in 4/64 pairs including
  larger sizes. With 249 dense included, the array path breached 9/96 overall.
- Dense at 250 and above improved in 28/32 pairs, including all 16 mixed
  comparisons. At 500 mixed the within-pair speedups were 1.30×, 2.64×,
  3.50× and 4.66×. Unit dense was slower once at 250, twice at 300 on
  host 1, and once at 500. This boundary does not guarantee a speedup.
- The 249 unit task retries the same 31,125 cell probes in both versions.
  The array still appends and uses standard contains. The new storage type
  is a concrete generic argument at two call sites. The three phases share
  the type parameter and use no existential or per-cell selection branch.
  Standard Release driver logs show -O -whole-module-optimization. These
  flags allow specialization but do not prove the optimizer eliminated
  witness calls. No optimized SIL or assembly was captured. Hashing cannot
  explain a slowdown on this array path. A controlled comparison of generated
  code and repeated 249-unit timings would help distinguish compiler effects
  from host load. No further sweep or threshold tuning was done.
- Simulator variability, five samples per trial and one held-out mixed seed
  limit inference. Measurements cover automatic row placement on four tracks.
  No reliable per-arrangement allocation or peak-memory instrument was available.
  No memory estimate is inferred from build or test-process totals.

## Source, checks and reproduction

Baseline A b56e3cdbc8c197bec450b12f598a5c749a3bcae5. Selective product
b363982536ee5cb2e44ec20edc3c9dcbdd420f44. Tests 7e2fc6ee23624b8ad0451b1e6c826b45db4ecc47.
[Debug](https://github.com/exyte/Grid/actions/runs/51928350155/job/160551458398)
passed 22/22 with no skips and swift build, followed by a successful
[Release](https://github.com/exyte/Grid/actions/runs/51928350153/job/160551458293)
oracle 2/2 and pilot 3/3 before the sweep. Debug requires the selection check
at 249, 250 and 251 and a five-track case on both axes and both packings.
The latter checks all IDs and inclusive coordinates after clipping a large
span, resolving a collision and placing partial starts in both dimensions.

[Sweep](https://github.com/exyte/Grid/actions/runs/51929247456) B and harness
925baeea018fce619adae21a06a8c9e6fe6793cf have the same product tree as the tested candidate.
The [Debug](https://github.com/exyte/Grid/actions/runs/51929247440/job/160554251196)
and [Release](https://github.com/exyte/Grid/actions/runs/51929247409/job/160554250941)
jobs on that revision also passed.

- [Sweep host 1 ABBA](https://github.com/exyte/Grid/actions/runs/51929247456/job/160554251382) [archive](https://github.com/exyte/Grid/actions/runs/51929247456/artifacts/17905217859) SHA-256 `81e33aaaf86c66628133244ad3d1fd787fe8843e8796e062e9a78f2d335e4332`
- [Sweep host 2 BAAB](https://github.com/exyte/Grid/actions/runs/51929247456/job/160554251181) [archive](https://github.com/exyte/Grid/actions/runs/51929247456/artifacts/17905101980) SHA-256 `1a2ccc838c97ba0b593b069742fb0e16403818ae82f01712a8ca75ee616e484c`
- [Standard pair before sweep](https://github.com/exyte/Grid/actions/runs/51928350157/job/160551458470) [archive](https://github.com/exyte/Grid/actions/runs/51928350157/artifacts/17904997134) SHA-256 `945031f310efd27e4b3a719dfff5b1bce7488d07e388440f2843df371953d9ae`
- [Standard pair alongside sweep](https://github.com/exyte/Grid/actions/runs/51929247423/job/160554250953) [archive](https://github.com/exyte/Grid/actions/runs/51929247423/artifacts/17905541742) SHA-256 `6704426bce204378f99ba9e3cd6ae16ca2904e407d1346676252cd58033d3f12`

Follow the [workflow](../.github/workflows/a09-sweep.yml) with the opt-in
`[a09-sweep]` marker in the PR body on synchronization. Both jobs used
macos-15-arm64 20261215.0602.1, macOS 15.8.3 24H241, Xcode 26.3 17C529,
Swift 6.2.4 and iPhone 17 simulator iOS 26.2 23C54. The two disposable
checkouts receive the identical [patch](../scripts/a09-sweep.patch).
The original timer and assertions remain intact. Each fresh process uses
separate DerivedData, Release -O, ENABLE_TESTABILITY=YES, inherited conditions
plus A09_BENCH and serial XCTest. Only the log checker changes in the runner
copy. The standard pilot and oracle files are unchanged in the repository.

For each trial 0–3 use `python3 scripts/check-a09-sweep.py --selective results/0/xctest.log`
with the corresponding index. All eight trial files with grid dimensions,
numeric IDs and inclusive ordered coordinates were identical (32 grids,
6,900 placements each). The jobs used cmp within each host. Across hosts
`shasum -a 256 results/*.txt` returned `3f404809356a9f88a9a2b6d523274b7f6be35e683361cf909dce6ef9d33edb27` for each file.

[Raw CSV](a09-selective.csv) contains all 1,280 ns samples in execution order
from the verified Sweep row lines, plus the 256 median and unscaled MAD pairs.
Run `python3 docs/a09-sweep.py --selective` to check all summaries and
reproduce the table. Values are B median minus A median in µs within adjacent
pairs. Positive means slower. The last column counts breaches on the array path.

| n | seed | workload | packing | 1 AB | 1 BA | 2 BA | 2 AB | above budget |
|---:|---:|---|---|---:|---:|---:|---:|---:|
| 25 | 42 | unit | sparse | -1.459 | -7.292 | -0.667 | +26.625 | 0 |
| 25 | 42 | unit | dense | -48.084 | -1.417 | +3.292 | -31.749 | 0 |
| 25 | 941 | mixed | sparse | -3.250 | +0.208 | +0.167 | +2.000 | 0 |
| 25 | 941 | mixed | dense | +2.709 | -8.166 | +11.292 | +4.125 | 0 |
| 50 | 42 | unit | sparse | +3.750 | +0.459 | +0.584 | +4.000 | 0 |
| 50 | 42 | unit | dense | -69.042 | +13.000 | +3.167 | +12.417 | 0 |
| 50 | 941 | mixed | sparse | -0.168 | +3.459 | +29.750 | +1.000 | 0 |
| 50 | 941 | mixed | dense | -230.708 | -183.583 | -279.958 | -286.542 | 0 |
| 100 | 42 | unit | sparse | +2.792 | +2.042 | -54.083 | -10.542 | 0 |
| 100 | 42 | unit | dense | -61.000 | -55.958 | +14.333 | +73.250 | 0 |
| 100 | 941 | mixed | sparse | -27.209 | -92.959 | -0.876 | +9.125 | 0 |
| 100 | 941 | mixed | dense | +368.542 | -80.208 | -450.709 | -1330.291 | 1 |
| 249 | 42 | unit | sparse | -96.417 | -29.875 | +17.917 | +20.124 | 0 |
| 249 | 42 | unit | dense | +434.625 | -53.500 | +633.167 | +1088.666 | 3 |
| 249 | 941 | mixed | sparse | +8.250 | -186.917 | -6.292 | +38.709 | 0 |
| 249 | 941 | mixed | dense | +12156.208 | -15415.542 | -3983.375 | -2817.417 | 1 |
| 250 | 42 | unit | sparse | +37.667 | +24.917 | +20.541 | -1.375 | 0 |
| 250 | 42 | unit | dense | -5110.959 | -1532.250 | +740.000 | -9946.792 | – |
| 250 | 941 | mixed | sparse | -184.750 | +28.709 | -292.374 | -308.958 | 0 |
| 250 | 941 | mixed | dense | -2047.708 | -17341.625 | -49783.459 | -87286.334 | – |
| 251 | 42 | unit | sparse | +0.166 | -129.417 | +14.833 | -134.042 | 0 |
| 251 | 42 | unit | dense | -1862.667 | -4049.958 | -3263.499 | -11243.416 | – |
| 251 | 941 | mixed | sparse | -20.625 | +17.249 | -65.584 | -774.500 | 0 |
| 251 | 941 | mixed | dense | -11363.375 | -8962.208 | -15393.375 | -77971.749 | – |
| 300 | 42 | unit | sparse | +177.416 | -203.792 | -197.708 | -3.417 | 1 |
| 300 | 42 | unit | dense | +760.250 | +72.792 | -8675.626 | -4946.000 | – |
| 300 | 941 | mixed | sparse | +9.791 | +91.459 | -120.000 | -134.041 | 1 |
| 300 | 941 | mixed | dense | -20624.458 | -13531.834 | -17925.333 | -157940.624 | – |
| 500 | 42 | unit | sparse | +85.708 | -10.167 | -356.666 | -25.500 | 1 |
| 500 | 42 | unit | dense | +6631.375 | -19003.626 | -13339.083 | -15369.750 | – |
| 500 | 941 | mixed | sparse | +288.084 | -170.084 | -146.333 | +1.542 | 1 |
| 500 | 941 | mixed | dense | -16855.000 | -77899.583 | -98186.709 | -116551.084 | – |

## Separate standard paired pilots

These two independent jobs on the test and sweep revisions used the unchanged
seed 42 pilot. Their 2,408-line ordered diagnostics matched the original
streams in [the first study](a09-paired.md). They are excluded from the
sweep counts. Before the sweep, 100 mixed sparse increased 78.500 µs in BA
and decreased in AB. Alongside the sweep, 100 unit dense increased 657.917 µs
in AB with B MAD 617.126 µs and decreased in BA. Even 500 mixed dense switched
from slower to faster between orders in that job. Retain these counterexamples.

<details>
<summary>Before sweep, median ± MAD in ns, A/B and raw ns</summary>

|Case|AB A|AB B|A/B|BA A|BA B|A/B|
|---|---:|---:|---:|---:|---:|---:|
|100 unit sparse|147625 ± 36541|51125 ± 4042|2.89×|46292 ± 209|47666 ± 875|0.97×|
|100 unit dense|1094916 ± 19918|498584 ± 2043|2.20×|468917 ± 6458|491500 ± 8708|0.95×|
|100 mixed sparse|106000 ± 26708|78833 ± 1125|1.34×|84166 ± 7791|162666 ± 750|0.52×|
|100 mixed dense|1373125 ± 190875|1138083 ± 9042|1.21×|1420542 ± 303667|1196083 ± 8709|1.19×|
|500 unit sparse|671792 ± 175792|339916 ± 8957|1.98×|402458 ± 55708|341667 ± 9167|1.18×|
|500 unit dense|342107833 ± 82124041|19405333 ± 1775499|17.63×|30407875 ± 8684375|21498834 ± 274541|1.41×|
|500 mixed sparse|1959625 ± 71333|1106208 ± 59416|1.77×|865292 ± 1125|926667 ± 15167|0.93×|
|500 mixed dense|337263042 ± 174539958|72165041 ± 21551208|4.67×|195552875 ± 7521708|39221375 ± 2916959|4.99×|

```
100 unit sparse
AB A 184166 123833 96625 147625 193958
AB B 68750 66750 47542 47083 51125
BA B 72500 53042 47666 46791 47084
BA A 68375 47250 46083 46292 46208
100 unit dense
AB A 1094916 1120959 1083833 1114834 617833
AB B 496541 478167 549250 499625 498584
BA B 513125 482792 491500 478958 497208
BA A 465083 468917 462459 478792 481208
100 mixed sparse
AB A 134000 191958 86708 106000 79292
AB B 79958 78375 78833 83667 77708
BA B 212375 168792 162583 161916 162666
BA A 84166 77208 76375 244792 181375
100 mixed dense
AB A 1182250 1373125 1228375 3316625 4047167
AB B 1271917 1418250 1138083 1129041 1136459
BA B 3428042 1196083 1193542 1204792 1172125
BA A 2594125 1713792 1116875 1420542 1110500
500 unit sparse
AB A 671792 928750 1004917 529958 496000
AB B 332292 369875 330959 394000 339916
BA B 341667 332500 1679917 359833 339417
BA A 346750 402458 356667 710375 658875
500 unit dense
AB A 577826708 430476458 342107833 259983792 284806083
AB B 22339542 49714166 17880417 19405333 17629834
BA B 19098041 21424167 21498834 21773375 65100000
BA A 39092250 30407875 20480209 24313292 39175917
500 mixed sparse
AB A 2363625 1888292 1945917 1959625 131450750
AB B 1140500 1046792 1106208 991125 1207375
BA B 911500 926667 935291 897500 1666708
BA A 875250 865292 864333 864167 872291
500 mixed dense
AB A 697283791 337263042 162723084 308631334 583555334
AB B 117108500 112214834 50613833 51962500 72165041
BA B 35727208 36304416 39804500 62024833 39221375
BA A 172522541 178885584 195552875 203074583 195867542
```
</details>

<details>
<summary>Alongside sweep, median ± MAD in ns, A/B and raw ns</summary>

|Case|AB A|AB B|A/B|BA A|BA B|A/B|
|---|---:|---:|---:|---:|---:|---:|
|100 unit sparse|46959 ± 834|109125 ± 42708|0.43×|46667 ± 583|47750 ± 209|0.98×|
|100 unit dense|472250 ± 5292|1130167 ± 617126|0.42×|501042 ± 21125|490833 ± 7583|1.02×|
|100 mixed sparse|161250 ± 1250|86917 ± 3584|1.86×|76708 ± 583|80208 ± 333|0.96×|
|100 mixed dense|4860292 ± 935625|2057333 ± 576750|2.36×|1296750 ± 186708|1163125 ± 12125|1.11×|
|500 unit sparse|829833 ± 200500|384583 ± 42250|2.16×|573083 ± 122708|745500 ± 12334|0.77×|
|500 unit dense|36016916 ± 3344542|141548625 ± 60200750|0.25×|65940833 ± 10863667|22421292 ± 7562208|2.94×|
|500 mixed sparse|910125 ± 23084|980000 ± 31625|0.93×|1096542 ± 181000|1302500 ± 355000|0.84×|
|500 mixed dense|78614208 ± 7998708|188879333 ± 81752667|0.42×|167239417 ± 79106708|42398375 ± 5371791|3.94×|

```
100 unit sparse
AB A 95333 48292 46959 46625 46125
AB B 172167 202209 72542 109125 66417
BA B 89959 49125 47542 47541 47750
BA A 79708 56000 46667 46084 46125
100 unit dense
AB A 465958 466958 490375 473167 472250
AB B 1814417 7187375 1130167 532459 513041
BA B 486625 507959 483250 490833 509000
BA A 468458 522167 501042 493042 638292
100 mixed sparse
AB A 190459 161250 159667 162500 160041
AB B 83333 86917 80000 89875 246834
BA B 84917 79958 80208 79875 83291
BA A 82833 77583 76666 76708 76125
100 mixed dense
AB A 12581375 2539708 5353792 3924667 4860292
AB B 2634083 2057333 1180334 1242792 2310083
BA B 1179000 1306750 1163125 1151000 1162542
BA A 1110042 1115250 1296750 2531208 61601667
500 unit sparse
AB A 384500 829833 629333 2011792 835458
AB B 384583 382542 342333 451208 677750
BA B 804000 732875 745500 753417 733166
BA A 755125 695791 573083 460500 375209
500 unit dense
AB A 36016916 39361458 50687500 26062166 33846541
AB B 281980333 77664875 141548625 100686542 201749375
BA B 22421292 17247833 14859084 33753125 35243917
BA A 46576917 111478334 65940833 58313292 76804500
500 mixed sparse
AB A 1000333 910125 883459 921833 887041
AB B 47205500 948375 980000 979291 1068834
BA B 947500 1068542 2367166 1961000 1302500
BA A 915542 1096542 2024042 23318792 1006292
500 mixed dense
AB A 171257417 75757584 78614208 70615500 148128000
AB B 122367125 270632000 391976750 188879333 91121916
BA B 31998542 31338667 42398375 47770166 45603083
BA A 83202042 246346125 251789958 167239417 138382875
```
</details>
