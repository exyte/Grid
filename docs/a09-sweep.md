# A09 small-grid follow-up

## Decision

Keep PR #56 in draft. The expanded experiment found no scenario exceeding the
[predeclared budget](a09-paired.md#decision-rule-declared-before-the-follow-up) in all four
adjacent pairs. **13 of 96** small-grid comparisons exceeded it, spread over nine cases.
The practical cost on small grids remains uncertain. No crossover was added.
These samples do not identify a stable occupied-cell cutoff. A future crossover would need
independent fixtures and comparison against both implementations.

- At 100 mixed sparse, seed 42, the original two slowdowns did not consistently recur.
  The additional seed 2026 was slower in all four pairs, exceeding budget only in BA on both
  hosts (+151.959 and +129.667 µs). B medians and MAD in those pairs were
  227.584 ± 110.626 and 206.000 ± 18.458 µs. In AB the increases were 14.625 and 2.999 µs.
- At 100 unit dense one of four pairs exceeded budget, one favored B. At 50 unit dense
  and 50 mixed dense seed 42, both orders exceeded budget on host 2 alone.
  Even within a host timings varied. For example, one 50 unit dense array call took
  3.355 ms while the median for its five calls was 0.150 ms. All samples were retained.
- At 250 unit sparse the Set was slower in all pairs. At 250 and 500 the Set was faster
  for every dense case in every pair. At 500 mixed dense seed 42 the within-pair speedups
  were 2.37×, 5.18×, 5.11× and 3.63×. Do not infer a general improvement from these cases.
- Five observations per trial, simulator scheduling, random hash seeds and fixed case
  order limit precision. No reliable per-arrangement allocation or peak-memory trace
  was available from this hosted simulator harness. Process-wide build or XCTest
  memory includes unrelated work, so no memory estimate is reported.

## Data and reproduction

[Run](https://github.com/exyte/Grid/actions/runs/51924395543) at B c725654fb7c38836477b5bb3da1a026072a32913,
with production sources identical to 9c95ee5f370d68f5ab1bbbb3082d3af4109ce7f8, versus A b56e3cdbc8c197bec450b12f598a5c749a3bcae5.
The budget was committed first at 0c8ccb2320000463f16636bc6241a666018052e7.
The standard jobs used PR merge e31e460251c52344e3476b287bbf98c43daf0e7b.
Debug passed 20/20 with zero skips and swift build. Standard Release passed oracle 2/2 and pilot 3/3.
The expanded jobs each passed the same two oracles and extended pilot in each process.

- [1 ABBA](https://github.com/exyte/Grid/actions/runs/51924395543/job/160538921132) [archive](https://github.com/exyte/Grid/actions/runs/51924395543/artifacts/17903565305) SHA-256 `357e781fd835a3599ed4cc9555f6f78995621d606f453dbb65907c38ea05ec63`
- [2 BAAB](https://github.com/exyte/Grid/actions/runs/51924395543/job/160538921424) [archive](https://github.com/exyte/Grid/actions/runs/51924395543/artifacts/17903054026) SHA-256 `e8c7fe92984c0c9b22ecdaf7b2ae8225bcd426478d3fbe012d9348d3ac289bfe`
- [Unmodified pilot ABBA](https://github.com/exyte/Grid/actions/runs/51924395450/job/160538921004) [archive](https://github.com/exyte/Grid/actions/runs/51924395450/artifacts/17902629128) SHA-256 `3adccd9e82a556ebd890239dae975133046591aaf594dffbbb0ed920b54f6700`
- [Debug](https://github.com/exyte/Grid/actions/runs/51924395503/job/160538920857) [archive](https://github.com/exyte/Grid/actions/runs/51924395503/artifacts/17902462993) SHA-256 `276be7a500f9ca21e65503e4a0e75037efe48dea16bdd32e3626b04f8f90e969`
- [Standard Release](https://github.com/exyte/Grid/actions/runs/51924395454/job/160538920902) [archive](https://github.com/exyte/Grid/actions/runs/51924395454/artifacts/17903046857) SHA-256 `3a129cb483f12c2840b7de2f17aed1ba4a5294e0fdb151d7083a7b878d85f7e4`

The [workflow](https://github.com/exyte/Grid/blob/c725654fb7c38836477b5bb3da1a026072a32913/.github/workflows/a09-sweep.yml) opts in via `[a09-sweep]` in the PR
body on synchronization of this branch. Use two separate macos-15-arm64 hosted jobs
(image 20261215.0602.1, macOS 15.8.3 24H241, Xcode 26.3 17C529, Swift 6.2.4,
iPhone 17 simulator iOS 26.2 23C54). In each job check out A and B side by side.
Apply [the same test patch](https://github.com/exyte/Grid/blob/c725654fb7c38836477b5bb3da1a026072a32913/scripts/a09-sweep.patch) to both disposable trees.
It adds sizes and seed 2026 for mixed spans and emits placements after each case.
Unit spans are independent of seed. The timer, warmup, seed 42 generator, four
tracks, row flow and assertions are unchanged. Each trial uses a fresh process and
DerivedData via a copy of scripts/a09.sh pilot with only the log checker substituted.
Release uses -O, ENABLE_TESTABILITY=YES, inherited conditions plus A09_BENCH,
serial execution and driver verification for both modules.

Run `python3 scripts/check-a09-sweep.py results/0/xctest.log` for each trial 0–3
in each archive. For every trial, `grep '^Placement ' results/0/xctest.log | shasum -a 256`
(adjust trial index) gives `0f3e80460259e745530d59f888d5a9644c7fdcf1d618f110e843c959abb046bc`.
All eight outputs match on 36 dimensions records and 5,610 ordered ID/start/end records.
Each host also compared its four files byte for byte.

[CSV](a09-sweep.csv) preserves all 1,440 integer ns observations from the verified Sweep row
lines, with per-trial median and unscaled MAD. Run `python3 docs/a09-sweep.py` to
recompute all 288 summaries and the table. Columns show B median minus A median
in µs. Positive values mean slower with Set. Only adjacent trials on the same host
are compared. The final column counts pairs above budget for sizes through 100.

| n | seed | workload | packing | 1 AB | 1 BA | 2 BA | 2 AB | above budget |
|---:|---:|---|---|---:|---:|---:|---:|---:|
| 10 | 42 | unit | sparse | +0.834 | +2.167 | +0.709 | +0.625 | 0 |
| 10 | 42 | unit | dense | +14.208 | +0.583 | +1.334 | -1.750 | 0 |
| 10 | 42 | mixed | sparse | +9.958 | +1.542 | +4.042 | -1.208 | 0 |
| 10 | 42 | mixed | dense | +3.458 | +3.042 | +0.250 | +17.750 | 0 |
| 10 | 2026 | mixed | sparse | +3.916 | +2.458 | +1.667 | +12.125 | 0 |
| 10 | 2026 | mixed | dense | +3.750 | +0.084 | +2.167 | +1.167 | 0 |
| 25 | 42 | unit | sparse | +5.291 | +2.542 | +2.709 | +3.542 | 0 |
| 25 | 42 | unit | dense | +63.042 | +12.458 | -4.708 | +7.917 | 1 |
| 25 | 42 | mixed | sparse | +3.292 | +15.042 | +5.375 | -11.541 | 0 |
| 25 | 42 | mixed | dense | +11.542 | -193.333 | +7.749 | +12.167 | 0 |
| 25 | 2026 | mixed | sparse | +5.416 | -2.542 | +6.792 | +13.209 | 0 |
| 25 | 2026 | mixed | dense | +94.500 | +8.001 | -59.083 | +10.500 | 1 |
| 50 | 42 | unit | sparse | +4.208 | +5.459 | -19.917 | -5.875 | 0 |
| 50 | 42 | unit | dense | -57.208 | +29.125 | +223.167 | +311.251 | 2 |
| 50 | 42 | mixed | sparse | +10.666 | +4.459 | +6.250 | +12.084 | 0 |
| 50 | 42 | mixed | dense | -0.625 | +37.292 | +380.625 | +203.126 | 2 |
| 50 | 2026 | mixed | sparse | +6.833 | +9.126 | +8.999 | +10.125 | 0 |
| 50 | 2026 | mixed | dense | +69.875 | +25.750 | -283.167 | +764.501 | 2 |
| 100 | 42 | unit | sparse | -39.500 | +0.375 | +8.958 | +4.666 | 0 |
| 100 | 42 | unit | dense | +207.625 | +28.083 | +39.167 | -280.666 | 1 |
| 100 | 42 | mixed | sparse | -6.459 | +2.708 | +3.875 | -2.333 | 0 |
| 100 | 42 | mixed | dense | +391.375 | -234.626 | -103.208 | -234.291 | 1 |
| 100 | 2026 | mixed | sparse | +14.625 | +151.959 | +129.667 | +2.999 | 2 |
| 100 | 2026 | mixed | dense | -265.542 | +941.833 | -178.750 | -1186.708 | 1 |
| 250 | 42 | unit | sparse | +135.792 | +8.708 | +2.916 | +130.459 | – |
| 250 | 42 | unit | dense | -3136.000 | -2601.833 | -2646.708 | -1068.542 | – |
| 250 | 42 | mixed | sparse | -104.458 | -85.334 | -95.168 | -404.000 | – |
| 250 | 42 | mixed | dense | -1444.292 | -4427.583 | -1062.333 | -16094.917 | – |
| 250 | 2026 | mixed | sparse | -41.250 | -31.375 | -82.459 | +120.041 | – |
| 250 | 2026 | mixed | dense | -5959.042 | -8381.250 | -6632.583 | -8185.792 | – |
| 500 | 42 | unit | sparse | -46.875 | -207.792 | -70.417 | -61.042 | – |
| 500 | 42 | unit | dense | -9367.250 | -24885.625 | -3793.000 | -7102.792 | – |
| 500 | 42 | mixed | sparse | -45.958 | -755.709 | -971.959 | +37.167 | – |
| 500 | 42 | mixed | dense | -45524.083 | -153208.167 | -145816.668 | -92214.417 | – |
| 500 | 2026 | mixed | sparse | -309.167 | -768.875 | -404.167 | -64.583 | – |
| 500 | 2026 | mixed | dense | -31344.833 | -42236.083 | -51299.916 | -59758.042 | – |

## Separate unchanged paired pilot on the same revision

The [original paired workflow](https://github.com/exyte/Grid/actions/runs/51924395450)
also ran as part of CI on its own host. Its 100 unit dense increases of 60.000 and
40.001 µs and 100 mixed sparse increases of 6.749 and 7.709 µs are below the budget.
These are independent supporting results, excluded from the expanded experiment.
Median ± MAD in ns and within-pair speedup A/B follow.

|Case|AB A|AB B|A/B|BA A|BA B|A/B|
|---|---:|---:|---:|---:|---:|---:|
|100 unit sparse|51667 ± 5125|54708 ± 542|0.94×|46375 ± 375|53167 ± 376|0.87×|
|100 unit dense|470125 ± 5334|530125 ± 28292|0.89×|469458 ± 3291|509459 ± 11292|0.92×|
|100 mixed sparse|82334 ± 4417|89083 ± 2541|0.92×|77083 ± 375|84792 ± 1792|0.91×|
|100 mixed dense|1227291 ± 105125|1069458 ± 100916|1.15×|1137041 ± 34207|994417 ± 24667|1.14×|
|500 unit sparse|336542 ± 3583|272750 ± 917|1.23×|327291 ± 958|278750 ± 1042|1.17×|
|500 unit dense|20084083 ± 596542|16397459 ± 1133875|1.22×|35913750 ± 10015250|35080833 ± 7570917|1.02×|
|500 mixed sparse|1409292 ± 437708|468000 ± 15500|3.01×|944708 ± 61166|442375 ± 13834|2.14×|
|500 mixed dense|101124625 ± 35587917|24593834 ± 902084|4.11×|112510250 ± 9372125|24800166 ± 777792|4.54×|

<details>
<summary>Original paired workflow samples in ns, chronological within each case</summary>

```
100 unit sparse
AB A 93417 51667 47083 46542 57083
AB B 79500 57750 54708 54667 54166
BA B 72375 54250 53167 52917 52791
BA A 68250 52209 46375 46041 46000
100 unit dense
AB A 470125 466541 464791 491334 482750
AB B 530125 501833 520583 709417 604125
BA B 548542 513167 497750 509459 498167
BA A 477417 481834 468375 469458 466167
100 mixed sparse
AB A 82334 77917 86708 77000 86875
AB B 90958 86291 86542 104792 89083
BA B 88709 87500 84792 84375 83000
BA A 79291 77416 77083 76375 76708
100 mixed dense
AB A 1122166 1104625 1300458 1409458 1227291
AB B 968542 963208 1219208 1085667 1069458
BA B 994417 961667 1003584 1382292 969750
BA A 1110208 1102834 1246041 1194000 1137041
500 unit sparse
AB A 332959 336542 339125 623208 327792
AB B 277708 273666 271417 272750 271833
BA B 278750 279666 277708 273834 300666
BA A 327291 326458 1215958 334333 326333
500 unit dense
AB A 19487541 20084083 19696917 33034125 64100416
AB B 16397459 13527417 15263584 58922000 16408500
BA B 39128500 15881875 35080833 20410000 42651750
BA A 21761667 41337584 25898500 35913750 147264166
500 mixed sparse
AB A 2160958 975250 1847000 1409292 872709
AB B 673167 452500 478208 439916 468000
BA B 442375 1365500 445375 428541 426750
BA A 1424334 883542 875958 957125 944708
500 mixed dense
AB A 101124625 93122084 65536708 168717459 225933542
AB B 28312459 28535500 23691750 24593834 23826792
BA B 45515875 25577958 24800166 24138500 23874583
BA A 72888667 134430209 112510250 121882375 106723917
```
</details>
