#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
flags='$(inherited) A09_BENCH'
filters=(-only-testing:GridTests/A09Tests)
cases=2
case "${1:-}" in
  oracle) ;;
  pilot) filters+=(-only-testing:GridTests/A09Bench/testPilot); cases=3 ;;
  large) flags+=' A09_LARGE'; filters+=(-only-testing:GridTests/A09Bench/testLarge); cases=3 ;;
  *) echo "Usage: $0 oracle|pilot|large" >&2; exit 2 ;;
esac
command -v xcodebuild >/dev/null || { echo "Requires macOS with Xcode" >&2; exit 1; }
mkdir -p build/a09-results
out=$(mktemp -d "$PWD/build/a09-results/$1.XXXXXX")
derived=$(mktemp -d "$PWD/build/a09-derived.XXXXXX")
echo "Results: $out"
{
  git rev-parse HEAD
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
  -test-timeouts-enabled YES -default-test-execution-time-allowance 180 \
  -maximum-test-execution-time-allowance 180 -resultBundlePath "$out/Grid.xcresult" \
  2>&1 | tee "$out/xctest.log"
for module in Grid GridTests; do
  grep -E " -module-name $module " "$out/xctest.log" | grep -E ' -O ' | grep -F ' -enable-testing ' > "$out/$module.driver"
done
xcrun xcresulttool get test-results summary --path "$out/Grid.xcresult" > "$out/summary.json"
jq -e --argjson count "$cases" '.passedTests == $count and .totalTestCount == $count and .skippedTests == 0' "$out/summary.json"
if [[ $1 != oracle ]]; then
  python3 scripts/check-a09.py "$1" "$out/xctest.log"
fi
