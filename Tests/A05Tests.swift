import SwiftUI
import XCTest
@testable import Grid

final class A05Tests: XCTestCase {
    private struct Layout: LayoutArranging, LayoutPositioning {}

    func testZeroFractionWithSpace() throws {
        try checkGeometry([.fr(0)], width: 120)
    }

    func testAllZeroFractionsWithSpace() throws {
        try checkGeometry([.fr(0), .fr(0)], width: 120)
    }

    func testMixedFractionsWithSpace() throws {
        try checkGeometry([.fr(0), .fr(1)], width: 120)
    }

    func testZeroAvailableWidth() throws {
        try checkGeometry([.fr(0)], width: 0)
        try checkGeometry([.fr(1)], width: 0)
    }

    func testEmptyTracks() throws {
        try checkGeometry([], width: 120)
    }

    private func checkGeometry(_ tracks: [GridTrack], width: CGFloat) throws {
        let layout = Layout()
        let inputs = (0..<max(1, tracks.count)).map {
            ArrangementInfo(gridElement: GridElement(EmptyView(), id: AnyHashable($0)),
                            start: .default, span: .default)
        }
        let arrangement = layout.arrange(task: ArrangingTask(itemsInfo: inputs, tracks: tracks,
                                                              flow: .rows, packing: .sparse))
        let items = inputs.map {
            PositionedItem(bounds: CGRect(x: 0, y: 0, width: 10, height: 10), gridElement: $0.gridElement)
        }
        let result = layout.reposition(PositioningTask(items: items, arrangement: arrangement,
                                                       boundingSize: CGSize(width: width, height: 40),
                                                       tracks: tracks, contentMode: .fill, flow: .rows))
        let context = "\(tracks), width \(width)"
        if !tracks.isEmpty {
            XCTAssertEqual(result.items.count, inputs.count, context)
        }
        func checkSize(_ size: CGSize, _ label: String) {
            XCTAssertTrue(size.width.isFinite && size.width >= 0 && size.height.isFinite && size.height >= 0,
                          "\(context), \(label) size \(size)")
        }
        checkSize(try XCTUnwrap(result.totalSize, context), "total")
        for (index, item) in result.items.enumerated() {
            let origin = item.bounds.origin
            XCTAssertTrue(origin.x.isFinite && origin.y.isFinite, "\(context), item \(index) origin \(origin)")
            checkSize(item.bounds.size, "item \(index)")
        }
    }
}
