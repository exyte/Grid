import Dispatch
import SwiftUI
import XCTest
@testable import Grid

private struct A10Positioner: LayoutPositioning {}

private struct Fixture {
    let task: PositioningTask
    let expected: PositionedLayout

    // Coordinates in quarter points. One unit line has four items.
    // Mixed blocks tile three lines with 4 + 3 + 3 items.
    init(_ count: Int, rows: Bool, scroll: Bool, mixed: Bool, scale: Int) {
        precondition(count > 0 && count % (mixed ? 10 : 4) == 0)
        let lines = mixed ? count / 10 * 3 : count / 4
        let edges = [0, 80, 201, 361, 681]
        func index(_ f: Int, _ g: Int) -> GridIndex { rows ? [f, g] : [g, f] }
        func size(_ f: CGFloat, _ g: CGFloat) -> CGSize {
            rows ? CGSize(width: f, height: g) : CGSize(width: g, height: f)
        }
        func pixel(_ q: Int) -> CGFloat { CGFloat((q * scale + 2) / 4) / CGFloat(scale) }
        func start(_ line: Int) -> Int {
            scroll ? 112 * (line / 2) + 48 * (line % 2) : 80 * line
        }

        var arranged = [ArrangedItem]()
        var measured = [PositionedItem]()
        var answer = [PositionedItem]()
        for line in 0..<lines {
            let joined = mixed && line % 3 != 0
            let length = line.isMultiple(of: 2) ? 12 : 16
            for slot in 0..<(joined ? 3 : 4) {
                let last = joined && slot == 2 ? 3 : slot
                let element = GridElement(EmptyView(), id: AnyHashable(arranged.count))
                arranged.append(ArrangedItem(gridElement: element, startIndex: index(slot, line),
                                             endIndex: index(last, line)))
                let width: CGFloat = slot == 1 ? (line == 0 ? 30.25 : 24) : 18
                let height = CGFloat(length - (slot == 0 ? 0 : 3))
                let bounds = CGRect(origin: .zero, size: size(width, height))
                let alignment: GridAlignment = [.topLeading, .center, .bottomTrailing, .topLeading][slot]
                measured.append(PositionedItem(bounds: bounds, gridElement: element, alignment: alignment))

                let shift = scroll ? [0, 6, 12, 0][slot] : 0
                let x = pixel(edges[slot])
                let y = pixel(start(line) + shift)
                let origin = rows ? CGPoint(x: x, y: y) : CGPoint(x: y, y: x)
                let extent = size(pixel(edges[last + 1]) - x, pixel(start(line + 1) + shift) - y)
                answer.append(PositionedItem(bounds: CGRect(origin: origin, size: extent), gridElement: element))
            }
        }
        precondition(arranged.count == count)
        let layout = LayoutArrangement(columnsCount: rows ? 4 : lines, rowsCount: rows ? lines : 4,
                                       items: arranged)
        task = PositioningTask(items: Array(measured.reversed()), arrangement: layout,
                               boundingSize: size(170.25, CGFloat(lines * 20)),
                               tracks: [.pt(20), .fit, .fr(1), .fr(2)],
                               contentMode: scroll ? .scroll : .fill, flow: rows ? .rows : .columns,
                               displayScale: CGFloat(scale))
        expected = PositionedLayout(items: Array(answer.reversed()), totalSize: size(170, CGFloat(start(lines) / 4)))
    }

    func verify(_ result: PositionedLayout) {
        XCTAssertEqual(result.totalSize, expected.totalSize)
        XCTAssertEqual(result.items.count, expected.items.count)
        for (i, pair) in zip(result.items, expected.items).enumerated() {
            if pair.0.gridElement.id != pair.1.gridElement.id || pair.0.bounds != pair.1.bounds {
                return XCTFail("Mismatch at \(i): \(pair.0) expected \(pair.1)")
            }
        }
    }
}

private struct Collision: Hashable {
    let value: Int
    func hash(into hasher: inout Hasher) { hasher.combine(0) }
}

final class A10Tests: XCTestCase {
    // Characterize the current lookup behavior, without defining a public ID policy.
    func testFirstMatchesAndMeasurementOrder() {
        let a = AnyHashable(Collision(value: 1))
        let b = AnyHashable(Collision(value: 2))
        XCTAssertNotEqual(a, b)
        XCTAssertEqual(a.hashValue, b.hashValue)
        XCTAssertEqual(AnyHashable(Int8(7)), AnyHashable(Int(7)))

        func placed(_ id: AnyHashable?, _ cell: GridIndex) -> ArrangedItem {
            ArrangedItem(gridElement: GridElement(EmptyView(), id: id), startIndex: cell, endIndex: cell)
        }
        let layout = LayoutArrangement(columnsCount: 3, rowsCount: 4, items: [
            placed("dup", [0, 0]), placed(nil, [1, 0]), placed("anchor", [2, 0]),
            placed("dup", [0, 1]), placed(nil, [1, 1]),
            placed(a, [0, 2]), placed(b, [1, 2]), placed(Int8(7), [2, 2]),
            placed("unmeasured", [0, 3])
        ])
        func measured(_ id: AnyHashable?, _ width: CGFloat, _ height: CGFloat,
                      _ alignment: GridAlignment = .top) -> PositionedItem {
            PositionedItem(bounds: CGRect(x: 0, y: 0, width: width, height: height),
                           gridElement: GridElement(EmptyView(), id: id), alignment: alignment)
        }
        let items = [
            measured(b, 14, 14), measured("dup", 20, 12, .center),
            measured("unplaced", 99, 99), measured(nil, 30, 16),
            measured(Int(7), 18, 18), measured(a, 10, 10),
            measured(nil, 50, 20, .center), measured("anchor", 40, 32),
            measured("dup", 60, 24, .bottom)
        ]
        let task = PositioningTask(items: items, arrangement: layout, boundingSize: CGSize(width: 120, height: 100),
                                   tracks: [.fit, .fit, .fit], contentMode: .scroll, flow: .rows)
        let result = A10Positioner().reposition(task)
        // First measurements size both occurrences. Columns 20/30/40, rows 32/16/18/0.
        // Both duplicates use their first cell but each keeps its own offset and identity.
        let order = [0, 1, 3, 4, 5, 6, 7, 8]
        XCTAssertEqual(result.items.map { $0.gridElement.id }, order.map { items[$0].gridElement.id })
        XCTAssertEqual(result.items.map { $0.gridElement.debugID }, order.map { items[$0].gridElement.debugID })
        XCTAssertEqual(result.items.map { $0.bounds }, [
            CGRect(x: 20, y: 48, width: 30, height: 18),
            CGRect(x: 0, y: 10, width: 20, height: 32),
            CGRect(x: 20, y: 0, width: 30, height: 32),
            CGRect(x: 50, y: 48, width: 40, height: 18),
            CGRect(x: 0, y: 48, width: 20, height: 18),
            CGRect(x: 20, y: 6, width: 30, height: 32),
            CGRect(x: 50, y: 0, width: 40, height: 32),
            CGRect(x: 0, y: 8, width: 20, height: 32)
        ])
        XCTAssertEqual(result.totalSize, CGSize(width: 90, height: 66))
    }

    func testIntrinsicSpan() {
        // Two 10 pt probes and a 60 pt span give 30 pt each with ample space.
        let elements = (0..<3).map { GridElement(EmptyView(), id: $0) }
        let layout = LayoutArrangement(columnsCount: 2, rowsCount: 2, items: [
            ArrangedItem(gridElement: elements[0], startIndex: [0, 0], endIndex: [0, 0]),
            ArrangedItem(gridElement: elements[1], startIndex: [1, 0], endIndex: [1, 0]),
            ArrangedItem(gridElement: elements[2], startIndex: [0, 1], endIndex: [1, 1])
        ])
        let items = [2, 1, 0].map { i in
            PositionedItem(bounds: CGRect(x: 0, y: 0, width: i == 2 ? 60 : 10, height: 12),
                           gridElement: elements[i])
        }
        let task = PositioningTask(items: items, arrangement: layout, boundingSize: CGSize(width: 100, height: 50),
                                   tracks: [.fit, .fit], contentMode: .scroll, flow: .rows)
        let result = A10Positioner().reposition(task)
        XCTAssertEqual(result.items.map { $0.gridElement.id }, items.map { $0.gridElement.id })
        XCTAssertEqual(result.items.map { $0.bounds }, [
            CGRect(x: 0, y: 12, width: 60, height: 12),
            CGRect(x: 30, y: 0, width: 30, height: 12),
            CGRect(x: 0, y: 0, width: 30, height: 12)
        ])
        XCTAssertEqual(result.totalSize, CGSize(width: 60, height: 24))
    }

    func testOrderedFramesAndTotal() {
        for rows in [true, false] {
            for scroll in [true, false] {
                for mixed in [false, true] {
                    for scale in 1...3 {
                        let fixture = Fixture(20, rows: rows, scroll: scroll, mixed: mixed, scale: scale)
                        fixture.verify(A10Positioner().reposition(fixture.task))
                    }
                }
            }
        }
    }
}

#if A10_BENCH
#if DEBUG
#error("Run the A10 benchmark in Release")
#endif
final class A10Bench: XCTestCase {
    func testPositioning() {
        let engine = A10Positioner()
        for count in [100, 500, 1000] {
            for rows in [true, false] {
                for scroll in [true, false] {
                    for mixed in [false, true] {
                        let fixture = Fixture(count, rows: rows, scroll: scroll, mixed: mixed, scale: 2)
                        let task = fixture.task
                        fixture.verify(engine.reposition(task))
                        var samples = [UInt64]()
                        for _ in 0..<5 {
                            let start = DispatchTime.now().uptimeNanoseconds
                            let result = engine.reposition(task)
                            let end = DispatchTime.now().uptimeNanoseconds
                            fixture.verify(result)
                            samples.append(end - start)
                        }
                        let shape = mixed ? "mixed" : "unit"
                        let layout = task.arrangement
                        print("A10 \(count) \(task.flow) \(task.contentMode) \(shape) \(layout.rowsCount) \(layout.columnsCount) \(samples)")
                    }
                }
            }
        }
    }
}
#endif
