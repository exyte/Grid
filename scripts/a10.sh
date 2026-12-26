#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
flags='$(inherited) A10_BENCH'
filters=(-only-testing:GridTests/A09Tests -only-testing:GridTests/A10Tests -only-testing:GridTests/A10Bench/testPositioning)
cases=4
command -v xcodebuild >/dev/null || { echo "Requires macOS with Xcode" >&2; exit 1; }
mkdir -p build/a10-results
out=$(mktemp -d "$PWD/build/a10-results/run.XXXXXX")
derived=$(mktemp -d "$PWD/build/a10-derived.XXXXXX")
echo "Results: $out"
{
  git rev-parse HEAD
  shasum -a 256 Tests/A10Tests.swift scripts/a10.sh scripts/check-a10.py
  sw_vers
  uname -m
  xcodebuild -version
  swift --version
  xcrun simctl list runtimes
} 2>&1 | tee "$out/environment.log"
args=(-derivedDataPath "$derived" -project Grid.xcodeproj -scheme Grid -configuration Release
      -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2'
      ENABLE_TESTABILITY=YES "SWIFT_ACTIVE_COMPILATION_CONDITIONS=$flags")
xcodebuild "${args[@]}" -showBuildSettings > "$out/settings.log"
grep -E 'SWIFT_OPTIMIZATION_LEVEL = -O$' "$out/settings.log"
xcodebuild test "${args[@]}" "${filters[@]}" -parallel-testing-enabled NO \
  -test-timeouts-enabled YES -default-test-execution-time-allowance 360 \
  -maximum-test-execution-time-allowance 360 -resultBundlePath "$out/Grid.xcresult" \
  2>&1 | tee "$out/xctest.log"
for module in Grid GridTests; do
  grep -E " -module-name $module " "$out/xctest.log" | grep -E ' -O ' | grep -F ' -enable-testing ' > "$out/$module.driver"
done
xcrun xcresulttool get test-results summary --path "$out/Grid.xcresult" > "$out/summary.json"
jq -e --argjson count "$cases" '.passedTests == $count and .totalTestCount == $count and .skippedTests == 0' "$out/summary.json"
grep -F A10_BENCH "$out/GridTests.driver" >/dev/null
python3 scripts/check-a10.py "$out/xctest.log" | tee "$out/samples.csv"
