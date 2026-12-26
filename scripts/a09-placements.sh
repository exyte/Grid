#!/bin/bash
# CI-only diagnostic in each disposable checkout, after all timed pilots.
set -euo pipefail
test "${GITHUB_ACTIONS:-}" = true
file=Tests/A09Tests.swift
git diff --exit-code HEAD -- "$file"
trap 'git restore --source=HEAD -- "$file"' EXIT
# Reuse the private fixtures in the same file and keep the two oracle methods.
sed -i '' '/^    func testAutomatic() {$/a\
        recordPilotPlacements()
' "$file"
cat >> "$file" <<'SWIFT'

private func recordPilotPlacements() {
    for count in [100, 500] {
        for workload in [Workload.unit, .mixed] {
            for packing in [GridPacking.sparse, .dense] {
                let task = workload.task(count, .rows, packing)
                let result = A09Arranger().arrange(task: task)
                checkShape(result, task)
                print("Placement grid", count, workload.rawValue, packing, result.columnsCount, result.rowsCount)
                for item in result.items {
                    print("Placement item", item.gridElement.id!.base as! Int,
                          item.startIndex.column, item.startIndex.row, item.endIndex.column, item.endIndex.row)
                }
            }
        }
    }
}
SWIFT
bash scripts/a09.sh oracle | tee build/a09-results/diagnostic.log
out=build/a09-results/placements.txt
grep '^Placement ' build/a09-results/diagnostic.log > "$out"
test "$(grep -c '^Placement grid ' "$out")" -eq 8
test "$(grep -c '^Placement item ' "$out")" -eq 2400
