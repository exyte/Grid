# Arrangement benchmarks with 100 items (A02)

The [regression run](https://github.com/exyte/Grid/actions/runs/51914582020/job/160507394366)
at PR head `f7894ac` reported 7 items where 100 were expected. Both timing
tests passed with that shorter input. Keep the [seven-item measurements](ci-baseline.md)
separate. They cannot establish a speedup or slowdown for this workload.

## Reproduction

Follow the [CI commands](ci-baseline.md#reproduce) with parallel testing
disabled. In [ArrangingTest.swift](../Tests/ArrangingTest.swift), both
performance tests share `perfomanceArrangementsInfo`. It enumerates
`perfomanceGridElements` in ID order 0 through 99, pairing each element with
its corresponding span. Each fixture seeds drand48 with zero before drawing
100 pairs. The regression checks count and ordered element identity within
the fixture, since the seven ordinary elements reuse numeric IDs.

Each XCTest wall-clock sample times one `arranger.arrange(task:)` call.
The tests construct the task before entering `measure`, using row flow,
default starts and four equal fractional tracks. Only packing varies.

## Historical measurements on the CI baseline

The RED and timing runs used the original baseline from #49
(`0d7935931d415f03eacbcdf7aaab3158bac16943`), before A03 and A01.

[macOS CI](https://github.com/exyte/Grid/actions/runs/51915378897/job/160509935378)
tested PR head `c91e0974cf13b061bd1da5696eb624fca5937976` via merge
`136375da937467744034acdd3f1d66c08e2f3477`. The runner used macOS 15.8.3 arm64, Xcode 26.3 (17C529),
Swift 6.2.4 and the iPhone 17 simulator on iOS 26.2 in Debug.

All times below are microseconds. Multiply each logged XCTest `values`
entry in seconds by 1,000,000. Keep all ten samples in execution order.
Mean and median use those printed values. RSD comes from XCTest.

| Packing | Samples (µs) | Mean (µs) | Median (µs) | RSD |
| --- | --- | ---: | ---: | ---: |
| Dense | 152944, 140872, 123719, 139206, 134825, 136842, 153959, 154954, 237579, 196826 | 157172.6 | 146908 | 20.803% |
| Sparse | 9622, 9451, 9999, 13129, 8394, 10957, 8725, 9664, 10658, 12738 | 10333.7 | 9831.5 | 14.447% |

These measurements describe one hosted run. No timing threshold was added.
The regression and both benchmarks passed. Across the suite, six tests
passed, five existing positioning tests failed (column stages 1–3 and row
stages 1–2), and none were skipped. The discovery check and Swift package
build passed. The job failed because of the positioning assertions.

## Combined suite

[A02](https://github.com/exyte/Grid/pull/52) now builds on
[A01](https://github.com/exyte/Grid/pull/51) at
`7bdc4cb473d53f5a38cf63bba689791a274d3f2f`, which includes the
[A03 positioning tests](https://github.com/exyte/Grid/pull/53).
The [A01 run](https://github.com/exyte/Grid/actions/runs/51917649821)
passed 17 tests. A02 adds one fixture check for a total of 18.
See the A02 pull request description for the combined run and its own
100-item samples. The five failures above describe the earlier base.
