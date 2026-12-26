# Read the summary followed by the test tree from xcresulttool.
.[0] as $summary |
[
  "A10Tests/testOrderedFramesAndTotal",
  "A10Tests/testFirstMatchesAndMeasurementOrder",
  "A10Tests/testIntrinsicSpan",
  "A09Tests/testAutomatic",
  "A09Tests/testStartsAndCollisions",
  "ArrangingTest/testArrangementDensePerformance",
  "ArrangingTest/testArrangementDenseRows",
  "ArrangingTest/testArrangementSparsePerformance",
  "ArrangingTest/testArrangementSparseRows",
  "ArrangingTest/testPerformanceTaskUsesAll100PerformanceElements",
  "ArrangingWithStartsTest/testArrangementDenseRows",
  "ExplicitStartSpanTests/testCollisionOnLastTrackRestoresFullSpanForAutomaticPlacement",
  "ExplicitStartSpanTests/testExplicitSpanEndingExactlyOnLastTrackStaysIntact",
  "ExplicitStartSpanTests/testExplicitStartClipsSpanLikePartialStartOnLastTrack",
  "ExplicitStartSpanTests/testPositioningOnLastTrack",
  "PositionColumnScrollTest/testScrollModeColumnsFlowStage1",
  "PositionColumnScrollTest/testScrollModeColumnsFlowStage2",
  "PositionColumnScrollTest/testScrollModeColumnsFlowStage3",
  "PositionRowsScrollTest/testScrollModeColumnsFlowStage1",
  "PositionRowsScrollTest/testScrollModeColumnsFlowStage2",
  "ScrollPositioningContractTest/testOverlappingColumnSpans",
  "ScrollPositioningContractTest/testOverlappingRowSpans",
  "ScrollPositioningContractTest/testSharedPixelEdges"
] as $required |
[
  .[1].testNodes[] | recurse(.children[]?) |
  select(.nodeType == "Test Case" and (.result == "Passed" or .result == "Failed")) |
  .nodeIdentifier | rtrimstr("()") | split("/") | .[-2:] | join("/")
] | unique as $executed |
($required - $executed) as $missing |
if ($summary.totalTestCount | type) == "number" and $summary.totalTestCount >= ($required | length)
   and $summary.skippedTests == 0 and ($missing | length) == 0 then
  "All \($required | length) baseline methods executed, zero skipped. Total: \($summary.totalTestCount)"
else
  error("Total: \($summary.totalTestCount), skipped: \($summary.skippedTests), missing: \($missing), executed: \($executed)")
end
