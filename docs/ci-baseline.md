# Grid CI baseline

## Scope and plan

Start at master `8d88c0d39a086fbcb9b4fe3cfe0627e03e08a4b0`. Run the original
Xcode tests on an iOS Simulator, build the Swift package separately, and
retain both logs and the XCTest bundle for seven days. Compare subsequent
runs on the same toolchain before drawing performance conclusions.

* Package.swift uses Swift tools 5.3 and declares one library target,
  ExyteGrid, with no dependencies or test target. Use `swift build`.
* Grid.xcodeproj shares the Grid scheme with GridTests enabled. The four
  Swift files in Tests contain eight functional tests and two performance
  tests. Grid_Example belongs to the separate example project.
* No Actions workflow existed at the base. The legacy Travis configuration
  selected Xcode 12 and iOS 14. The local Linux checkout lacks Swift,
  Xcode and XCTest. Only hosted macOS runs count here.

## Reproduce

From a clean checkout on macOS 15 with the iOS 26.2 runtime and an
iPhone 17 simulator installed, run each check separately.

```bash
export DEVELOPER_DIR=/Applications/Xcode_26.3.app/Contents/Developer
xcodebuild test -project Grid.xcodeproj -scheme Grid -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2' \
  -parallel-testing-enabled NO -resultBundlePath Grid.xcresult
swift build
```

Choose a fresh result path for each run. Open the bundle in Xcode and
check the test count, failures and measured values. The workflow also
records the checked-out SHA, OS, architecture, tool versions and runtimes.
Hosted images can change, so check the environment log when comparing runs.

## Original measurements

Both ArrangingTest performance methods time one `arrange(task:)` per
XCTest measure iteration, using row flow and four equal fractional tracks.
The fixture seeds drand48 with zero and generates 100 span pairs, but
`perfomanceArrangementsInfo` enumerates the seven ordinary grid elements.
These are seven-item Debug samples. Setup is outside the measurement.
There are no new tests, timing thresholds or product changes.

### Observed baseline

[Push run 51911510867](https://github.com/exyte/Grid/actions/runs/51911510867)
checked out `7e5cc1592ac93ffc5460933a6f6aa0158a6f3815`, which adds only
the workflow to the base. The runner reported macOS 15.8.3 arm64,
Xcode 26.3 (17C529), Apple Swift 6.2.4 and iOS 26.2 (23C54).

SwiftPM built successfully (16.55 s). XCTest ran 10 tests in 5.133 s.
All five arrangement tests passed, including both measurements.
Five equality assertions failed, with zero unexpected failures.
The job failed and [uploaded the results](https://github.com/exyte/Grid/actions/runs/51911510867/artifacts/17898410573).

| Failing suite | Methods (suffix of testScrollModeColumnsFlow) | Assertion lines |
| --- | --- | --- |
| PositionColumnScrollTest | Stage1, Stage2, Stage3 | 68, 116, 164 |
| PositionRowsScrollTest | Stage1, Stage2 | 69, 117 |

[PR run 51912207937](https://github.com/exyte/Grid/actions/runs/51912207937)
tested the synthetic merge commit `9808eed9d5ef1db9dca7e0a66e33bf18d2212f9c`.
All ten methods ran, with five passes, the same five failures and zero
skips. SwiftPM succeeded. The [artifact](https://github.com/exyte/Grid/actions/runs/51912207937/artifacts/17898342562)
has a seven-day retention period.

CI runs on pull requests to any base and pushes to master. A separate
step reads the xcresulttool summary and test tree even after XCTest
fails. It requires all ten original methods to have passed or failed
and zero skipped tests across the run. Additional methods are welcome.
The xcodebuild step independently determines test success.

All values below from push run 51911510867 are microseconds per call, converted from the logged
XCTest seconds. The mean includes all ten samples. The median averages
the fifth and sixth sorted values.

| Packing | Samples in execution order | Mean | Median |
| --- | --- | ---: | ---: |
| Dense | 1274, 117, 86, 81, 88, 84, 86, 79, 83, 83 | 206.1 | 85 |
| Sparse | 372, 81, 58, 56, 56, 57, 56, 56, 65, 57 | 91.4 | 57 |

The first sample dominates the variance. Avoid extrapolating these
short measurements to large grids or release builds. Investigate the
five positioning failures against intended geometry in a separate
red-green-review cycle before changing expectations or implementation.
Keep this check failing until those differences are resolved.
