import Dispatch
import SwiftUI
import XCTest
@testable import Grid

private struct A09Arranger: LayoutArranging {}

private enum Workload: String {
    case unit, mixed

    func task(_ count: Int, _ flow: GridFlow, _ packing: GridPacking) -> ArrangingTask {
        var seed: UInt32 = 42
        let spans: [GridSpan] = [[1, 1], [2, 1], [1, 2], [2, 2]]
        let items = (0..<count).map { ordinal -> ArrangementInfo in
            seed = seed &* 1664525 &+ 1013904223
            return ArrangementInfo(gridElement: GridElement(EmptyView(), id: AnyHashable(ordinal)),
                                   start: .default, span: spans[self == .unit ? 0 : Int(seed >> 30)])
        }
        return ArrangingTask(itemsInfo: items, tracks: 4, flow: flow, packing: packing)
    }
}

// Frozen array search from b2c0ca2, restricted to small automatic inputs.
// Scan in fixed/growing coordinates independently of Grid's key paths and nextIndex.
private func automaticBaseline(_ task: ArrangingTask) -> LayoutArrangement {
    let rows = task.flow == .rows
    let width = task.tracks.count
    var occupied = [GridIndex]()
    var cursor = 0
    var height = 0
    func point(_ x: Int, _ y: Int) -> GridIndex { rows ? [x, y] : [y, x] }
    let items = task.itemsInfo.map { input -> ArrangedItem in
        let w = rows ? input.span.column : input.span.row
        let h = rows ? input.span.row : input.span.column
        if task.packing == .dense { cursor = 0 }
        while true {
            let x = cursor % width
            let y = cursor / width
            if x + w <= width {
                let cells = (y..<(y + h)).flatMap { row in
                    (x..<(x + w)).map { point($0, row) }
                }
                if !cells.contains(where: { occupied.contains($0) }) {
                    occupied += cells
                    height = max(height, y + h)
                    return ArrangedItem(gridElement: input.gridElement, startIndex: point(x, y),
                                        endIndex: point(x + w - 1, y + h - 1))
                }
            }
            cursor += 1
        }
    }
    return LayoutArrangement(columnsCount: rows ? width : height, rowsCount: rows ? height : width, items: items)
}

private func checkShape(_ result: LayoutArrangement, _ task: ArrangingTask) {
    XCTAssertEqual(result.items.count, task.itemsInfo.count)
    XCTAssertEqual(task.flow == .rows ? result.columnsCount : result.rowsCount, 4)
    var seen = Set<Int>()
    var cells = Set<GridIndex>()
    for item in result.items {
        guard let id = item.gridElement.id?.base as? Int, task.itemsInfo.indices.contains(id) else {
            return XCTFail("Unknown element")
        }
        XCTAssertTrue(seen.insert(id).inserted)
        XCTAssertEqual(item.gridElement.debugID, task.itemsInfo[id].gridElement.debugID)
        let a = item.startIndex, b = item.endIndex
        guard a.column >= 0, a.row >= 0, a.column <= b.column, a.row <= b.row,
              b.column < result.columnsCount, b.row < result.rowsCount else {
            return XCTFail("Out of bounds: \(item)")
        }
        for row in a.row...b.row {
            for column in a.column...b.column {
                XCTAssertTrue(cells.insert([column, row]).inserted, "Overlap at \(column),\(row)")
            }
        }
    }
}

final class A09Tests: XCTestCase {
    private func check(_ task: ArrangingTask, _ expected: LayoutArrangement) {
        let result = A09Arranger().arrange(task: task)
        checkShape(result, task)
        XCTAssertEqual(result.columnsCount, expected.columnsCount)
        XCTAssertEqual(result.rowsCount, expected.rowsCount)
        XCTAssertEqual(result.items.count, expected.items.count)
        for (index, pair) in zip(result.items, expected.items).enumerated() {
            let context = "\(task.flow) \(task.packing) output[\(index)]"
            XCTAssertEqual(pair.0.gridElement.id, pair.1.gridElement.id, context)
            XCTAssertEqual(pair.0.startIndex, pair.1.startIndex, context)
            XCTAssertEqual(pair.0.endIndex, pair.1.endIndex, context)
        }
    }

    func testAutomatic() {
        for flow in [GridFlow.rows, .columns] {
            for packing in [GridPacking.sparse, .dense] {
                for workload in [Workload.unit, .mixed] {
                    let task = workload.task(24, flow, packing)
                    let prefix: [GridSpan] = workload == .unit
                        ? Array(repeating: [1, 1], count: 4) : [[2, 1], [1, 1], [1, 2], [1, 1]]
                    XCTAssertEqual(task.itemsInfo.count, 24)
                    XCTAssertEqual(task.itemsInfo.prefix(4).map { $0.span }, prefix)
                    check(task, automaticBaseline(task))
                }
            }
        }
    }

    func testStartsAndCollisions() {
        for flow in [GridFlow.rows, .columns] {
            let rows = flow == .rows
            for packing in [GridPacking.sparse, .dense] {
                var task = Workload.unit.task(7, flow, packing)
                func configure(_ id: Int, _ x: Int?, _ y: Int?, _ w: Int, _ h: Int) {
                    task.itemsInfo[id].start = rows ? [x, y] : [y, x]
                    task.itemsInfo[id].span = rows ? [w, h] : [h, w]
                }
                configure(1, 0, 0, 2, 1)
                configure(2, 0, 0, 2, 1) // collision -> auto
                configure(3, 3, 0, 2, 2) // clipped
                configure(4, 3, nil, 2, 1) // clipped and shifted
                configure(5, nil, 1, 1, 1)

                func placed(_ id: Int, _ x: Int, _ y: Int, _ u: Int, _ v: Int) -> ArrangedItem {
                    ArrangedItem(gridElement: task.itemsInfo[id].gridElement,
                                 startIndex: rows ? [x, y] : [y, x], endIndex: rows ? [u, v] : [v, u])
                }
                check(task, LayoutArrangement(columnsCount: rows ? 4 : 3, rowsCount: rows ? 3 : 4, items: [
                    placed(1, 0, 0, 1, 0), placed(3, 3, 0, 3, 1), placed(4, 3, 2, 3, 2),
                    placed(5, 0, 1, 0, 1), placed(0, 2, 0, 2, 0), placed(2, 1, 1, 2, 1),
                    placed(6, 0, 2, 0, 2)
                ]))
            }
        }
    }
}

#if A09_BENCH
#if DEBUG
#error("Use the A09 Release runner")
#endif
final class A09Bench: XCTestCase {
    func testPilot() {
        run(100)
        run(500)
    }

    #if A09_LARGE
    func testLarge() { run(1000) }
    #endif

    private func run(_ count: Int) {
        let arranger = A09Arranger()
        for workload in [Workload.unit, .mixed] {
            for packing in [GridPacking.sparse, .dense] {
                let task = workload.task(count, .rows, packing)
                XCTAssertEqual(task.itemsInfo.count, count)
                let warmup = arranger.arrange(task: task)
                checkShape(warmup, task)
                XCTAssertEqual(warmup.items.map { $0.gridElement.id }, task.itemsInfo.map { $0.gridElement.id })
                XCTAssertEqual(warmup.items.map { $0.span }, task.itemsInfo.map { $0.span })
                let label = "n=\(count) workload=\(workload.rawValue) packing=\(packing)"
                var samples = [Int64]()
                for index in 0..<5 {
                    let start = DispatchTime.now().uptimeNanoseconds
                    let result = arranger.arrange(task: task)
                    let ns = Int64(DispatchTime.now().uptimeNanoseconds - start)
                    samples.append(ns)
                    print("A09 sample \(label) index=\(index) ns=\(ns)")
                    XCTAssertEqual(result, warmup)
                }
                let median = samples.sorted()[2]
                let mad = samples.map { abs($0 - median) }.sorted()[2]
                print("A09 summary \(label) median_ns=\(median) mad_ns=\(mad)")
            }
        }
    }
}
#endif
