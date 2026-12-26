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

final class A10Tests: XCTestCase {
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
