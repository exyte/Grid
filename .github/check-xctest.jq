# Read the summary followed by the test tree from xcresulttool.
.[0] as $summary |
[
  "ArrangingTest/testArrangementDensePerformance",
  "ArrangingTest/testArrangementDenseRows",
  "ArrangingTest/testArrangementSparsePerformance",
  "ArrangingTest/testArrangementSparseRows",
  "ArrangingWithStartsTest/testArrangementDenseRows",
  "PositionColumnScrollTest/testScrollModeColumnsFlowStage1",
  "PositionColumnScrollTest/testScrollModeColumnsFlowStage2",
  "PositionColumnScrollTest/testScrollModeColumnsFlowStage3",
  "PositionRowsScrollTest/testScrollModeColumnsFlowStage1",
  "PositionRowsScrollTest/testScrollModeColumnsFlowStage2"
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
