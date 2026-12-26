//
//  PositionColumnScrollTest.swift
//  GridTests
//
//  Created by Denis Obukhov on 13.05.2020.
//  Copyright © 2020 Exyte. All rights reserved.
//

import XCTest
import SwiftUI

#if os(iOS) || os(watchOS) || os(tvOS)
@testable import Grid
#else
@testable import GridMac
#endif

class PositionColumnScrollTest: XCTestCase {

    private struct MockPositioner: LayoutPositioning {}
    private let positioner = MockPositioner()
    private let mockView = AnyView(EmptyView())
    
    func testScrollModeColumnsFlowStage1() throws {
        let gridElements = [
            GridElement(self.mockView, id: AnyHashable(0)),
            GridElement(self.mockView, id: AnyHashable(1)),
            GridElement(self.mockView, id: AnyHashable(2)),
            GridElement(self.mockView, id: AnyHashable(3)),
            GridElement(self.mockView, id: AnyHashable(4))
        ]
        
        let positionedItems: [PositionedItem] = [
            PositionedItem(bounds: CGRect(x: -179.0, y: -20.0, width: 358.5, height: 162.5), gridElement: gridElements[0]),
            PositionedItem(bounds: CGRect(x: -179.0, y: -20.0, width: 70.00, height: 140.5), gridElement: gridElements[1]),
            PositionedItem(bounds: CGRect(x: -179.0, y: -20.0, width: 100.0, height: 360.5), gridElement: gridElements[2]),
            PositionedItem(bounds: CGRect(x: -179.0, y: -20.0, width: 358.5, height: 106.5), gridElement: gridElements[3]),
            PositionedItem(bounds: CGRect(x: -179.0, y: -20.0, width: 358.5, height: 128.5), gridElement: gridElements[4])
        ]
        
        let arrangedItems: [ArrangedItem] = [
            ArrangedItem(gridElement: gridElements[0], startIndex: [0, 0], endIndex: [0, 0]),
            ArrangedItem(gridElement: gridElements[1], startIndex: [1, 0], endIndex: [1, 0]),
            ArrangedItem(gridElement: gridElements[2], startIndex: [2, 0], endIndex: [2, 1]),
            ArrangedItem(gridElement: gridElements[3], startIndex: [0, 1], endIndex: [1, 1]),
            ArrangedItem(gridElement: gridElements[4], startIndex: [0, 2], endIndex: [2, 2])
        ]
        let arrangement = LayoutArrangement(columnsCount: 3, rowsCount: 3, items: arrangedItems)

        let task = PositioningTask(items: positionedItems,
                                   arrangement: arrangement,
                                   boundingSize: CGSize(width: 375.0, height: 647.0),
                                   tracks: [.fr(1), .fit, .fit],
                                   contentMode: .scroll,
                                   flow: .rows)
        
        let resultPositions = self.positioner.reposition(task)
        
        let referencePositionedItems = [
            PositionedItem(bounds: CGRect(x: 0.0, y: 9.0, width: 205.0, height: 181.0), gridElement: gridElements[0]),
            PositionedItem(bounds: CGRect(x: 205.0, y: 20.0, width: 70.00, height: 181.0), gridElement: gridElements[1]),
            PositionedItem(bounds: CGRect(x: 275.0, y: 0.0, width: 100.0, height: 361.0), gridElement: gridElements[2]),
            PositionedItem(bounds: CGRect(x: 0.0, y: 218.0, width: 275.0, height: 180.0), gridElement: gridElements[3]),
            PositionedItem(bounds: CGRect(x: 0.0, y: 361.0, width: 375.0, height: 129.0), gridElement: gridElements[4])
        ]
        let referencePositions = PositionedLayout(items: referencePositionedItems, totalSize: CGSize(width: 375, height: 490))

        XCTAssertEqual(resultPositions, referencePositions)
    }
    
    func testScrollModeColumnsFlowStage2() throws {
        let gridElements = [
            GridElement(self.mockView, id: AnyHashable(0)),
            GridElement(self.mockView, id: AnyHashable(1)),
            GridElement(self.mockView, id: AnyHashable(2)),
            GridElement(self.mockView, id: AnyHashable(3)),
            GridElement(self.mockView, id: AnyHashable(4))
        ]
        
        let positionedItems: [PositionedItem] = [
            PositionedItem(bounds: CGRect(x: -187.5, y: 3.0, width: 205.0, height: 316.5), gridElement: gridElements[0]),
            PositionedItem(bounds: CGRect(x: 17.5, y: 14.0, width: 70.00, height: 140.5), gridElement: gridElements[1]),
            PositionedItem(bounds: CGRect(x: 87.5, y: -20.0, width: 100.0, height: 382.5), gridElement: gridElements[2]),
            PositionedItem(bounds: CGRect(x: -185.5, y: 212.0, width: 271.5, height: 150.5), gridElement: gridElements[3]),
            PositionedItem(bounds: CGRect(x: -179.0, y: 341.0, width: 358.5, height: 128.5), gridElement: gridElements[4])
        ]
        
        let arrangedItems: [ArrangedItem] = [
            ArrangedItem(gridElement: gridElements[0], startIndex: [0, 0], endIndex: [0, 0]),
            ArrangedItem(gridElement: gridElements[1], startIndex: [1, 0], endIndex: [1, 0]),
            ArrangedItem(gridElement: gridElements[2], startIndex: [2, 0], endIndex: [2, 1]),
            ArrangedItem(gridElement: gridElements[3], startIndex: [0, 1], endIndex: [1, 1]),
            ArrangedItem(gridElement: gridElements[4], startIndex: [0, 2], endIndex: [2, 2])
        ]
        let arrangement = LayoutArrangement(columnsCount: 3, rowsCount: 3, items: arrangedItems)
        
        let task = PositioningTask(items: positionedItems,
                                   arrangement: arrangement,
                                   boundingSize: CGSize(width: 375.0, height: 647.0),
                                   tracks: [.fr(1), .fit, .fit],
                                   contentMode: .scroll,
                                   flow: .rows)

        let resultPositions = self.positioner.reposition(task)
        
        let referencePositionedItems = [
            PositionedItem(bounds: CGRect(x: 0.0, y: 0.0, width: 205.0, height: 317.0), gridElement: gridElements[0]),
            PositionedItem(bounds: CGRect(x: 205.0, y: 88.0, width: 70.00, height: 317.0), gridElement: gridElements[1]),
            PositionedItem(bounds: CGRect(x: 275.0, y: 42.0, width: 100.0, height: 467.0), gridElement: gridElements[2]),
            PositionedItem(bounds: CGRect(x: 0.0, y: 317.0, width: 275.0, height: 150.0), gridElement: gridElements[3]),
            PositionedItem(bounds: CGRect(x: 0.0, y: 467.0, width: 375.0, height: 129.0), gridElement: gridElements[4])
        ]
        
        let referencePosition = PositionedLayout(items: referencePositionedItems, totalSize: CGSize(width: 375, height: 596))
        
        XCTAssertEqual(resultPositions, referencePosition)
    }
    
    func testScrollModeColumnsFlowStage3() throws {
        let gridElements = [
            GridElement(self.mockView, id: AnyHashable(0)),
            GridElement(self.mockView, id: AnyHashable(1)),
            GridElement(self.mockView, id: AnyHashable(2)),
            GridElement(self.mockView, id: AnyHashable(3)),
            GridElement(self.mockView, id: AnyHashable(4))
        ]
        
        let positionedItems: [PositionedItem] = [
            PositionedItem(bounds: CGRect(x: 0.0, y: 0.0, width: 205.0, height: 316.5), gridElement: gridElements[0]),
            PositionedItem(bounds: CGRect(x: 205.0, y: 88.0, width: 70.00, height: 140.5), gridElement: gridElements[1]),
            PositionedItem(bounds: CGRect(x: 275.0, y: 42.0, width: 100.0, height: 382.5), gridElement: gridElements[2]),
            PositionedItem(bounds: CGRect(x: 2.0, y: 317.0, width: 271.5, height: 150.5), gridElement: gridElements[3]),
            PositionedItem(bounds: CGRect(x: 8.5, y: 467.0, width: 358.5, height: 128.5), gridElement: gridElements[4])
        ]
        
        let arrangedItems: [ArrangedItem] = [
            ArrangedItem(gridElement: gridElements[0], startIndex: [0, 0], endIndex: [0, 0]),
            ArrangedItem(gridElement: gridElements[1], startIndex: [1, 0], endIndex: [1, 0]),
            ArrangedItem(gridElement: gridElements[2], startIndex: [2, 0], endIndex: [2, 1]),
            ArrangedItem(gridElement: gridElements[3], startIndex: [0, 1], endIndex: [1, 1]),
            ArrangedItem(gridElement: gridElements[4], startIndex: [0, 2], endIndex: [2, 2])
        ]
        let arrangement = LayoutArrangement(columnsCount: 3, rowsCount: 3, items: arrangedItems)
        
        let task = PositioningTask(items: positionedItems,
                                   arrangement: arrangement,
                                   boundingSize: CGSize(width: 375.0, height: 647.0),
                                   tracks: [.fr(1), .fit, .fit],
                                   contentMode: .scroll,
                                   flow: .rows)

        let resultPpositions = self.positioner.reposition(task)
        
        let referencePositionedItems = [
            PositionedItem(bounds: CGRect(x: 0.0, y: 0.0, width: 205.0, height: 317.0), gridElement: gridElements[0]),
            PositionedItem(bounds: CGRect(x: 205.0, y: 88.0, width: 70.00, height: 317.0), gridElement: gridElements[1]),
            PositionedItem(bounds: CGRect(x: 275.0, y: 42.0, width: 100.0, height: 467.0), gridElement: gridElements[2]),
            PositionedItem(bounds: CGRect(x: 0.0, y: 317.0, width: 275.0, height: 150.0), gridElement: gridElements[3]),
            PositionedItem(bounds: CGRect(x: 0.0, y: 467.0, width: 375.0, height: 129.0), gridElement: gridElements[4])
        ]
        
        let referencePosition = PositionedLayout(items: referencePositionedItems, totalSize: CGSize(width: 375, height: 596))
        
        XCTAssertEqual(resultPpositions, referencePosition)
    }
}

final class ScrollPositioningContractTest: XCTestCase {
    private struct Positioner: LayoutPositioning {}

    func testSharedPixelEdges() {
        let elements = (0..<4).map { GridElement(AnyView(EmptyView()), id: AnyHashable($0)) }
        let cells = elements.indices.map { index -> ArrangedItem in
            let cell: GridIndex = [index % 2, index / 2]
            return ArrangedItem(gridElement: elements[index], startIndex: cell, endIndex: cell)
        }
        let items = elements.indices.map { index in
            PositionedItem(bounds: CGRect(x: 0, y: 0,
                                          width: index % 2 == 0 ? 10.25 : 9.75,
                                          height: index < 2 ? 9.75 : 10.25),
                           gridElement: elements[index])
        }

        // Interior edges at 10.25 and 9.75 points. Both hit a half pixel at 2x.
        let cases: [(scale: CGFloat, x: CGFloat, y: CGFloat)] = [
            (1, 10, 10), (2, 10.5, 10), (3, 31.0 / 3, 29.0 / 3)
        ]
        for (scale, x, y) in cases {
            let task = PositioningTask(items: items,
                                       arrangement: LayoutArrangement(columnsCount: 2, rowsCount: 2, items: cells),
                                       boundingSize: CGSize(width: 20, height: 20),
                                       tracks: [.fit, .fit], contentMode: .scroll, flow: .rows,
                                       displayScale: scale)
            let layout = Positioner().reposition(task)
            XCTAssertEqual(layout.items.map(\.bounds), [
                CGRect(x: 0, y: 0, width: x, height: y),
                CGRect(x: x, y: 0, width: 20 - x, height: y),
                CGRect(x: 0, y: y, width: x, height: 20 - y),
                CGRect(x: x, y: y, width: 20 - x, height: 20 - y)
            ], "Scale \(scale)")
            XCTAssertEqual(layout.totalSize, CGSize(width: 20, height: 20))
        }
    }

    func testOverlappingRowSpans() {
        checkSpans(flow: .rows)
    }

    func testOverlappingColumnSpans() {
        checkSpans(flow: .columns)
    }

    private func checkSpans(flow: GridFlow) {
        func cell(_ fixed: Int, _ growing: Int) -> GridIndex {
            flow == .rows ? [fixed, growing] : [growing, fixed]
        }
        func frame(_ fixed: CGFloat, _ growing: CGFloat, _ length: CGFloat) -> CGRect {
            flow == .rows
                ? CGRect(x: fixed, y: growing, width: 10, height: length)
                : CGRect(x: growing, y: fixed, width: length, height: 10)
        }

        let lengths: [CGFloat] = [80, 10, 20, 120, 140]
        let elements = lengths.indices.map { GridElement(AnyView(EmptyView()), id: AnyHashable($0)) }
        let items = lengths.indices.map {
            PositionedItem(bounds: frame(0, 0, lengths[$0]), gridElement: elements[$0])
        }
        let cells = [
            ArrangedItem(gridElement: elements[0], startIndex: cell(0, 0), endIndex: cell(0, 0)),
            ArrangedItem(gridElement: elements[1], startIndex: cell(0, 1), endIndex: cell(0, 1)),
            ArrangedItem(gridElement: elements[2], startIndex: cell(0, 2), endIndex: cell(0, 2)),
            ArrangedItem(gridElement: elements[3], startIndex: cell(1, 0), endIndex: cell(1, 1)),
            ArrangedItem(gridElement: elements[4], startIndex: cell(2, 1), endIndex: cell(2, 2))
        ]
        // Reverse only the span proposals. The larger share must win in either order.
        var reversedSpans = cells
        reversedSpans.swapAt(3, 4)
        for arrangementItems in [cells, reversedSpans] {
            let task = PositioningTask(items: items,
                                       arrangement: LayoutArrangement(columnsCount: 3, rowsCount: 3, items: arrangementItems),
                                       boundingSize: CGSize(width: 30, height: 30),
                                       tracks: [.fr(1), .fr(1), .fr(1)], contentMode: .scroll, flow: flow)
            let layout = Positioner().reposition(task)

            // Shares 60 and 70 leave 80 intact and raise the shared track to 70.
            // Centering shifts the 10, 20 and 120 point items by 30, 25 and 15.
            XCTAssertEqual(layout.items.map(\.bounds), [
                frame(0, 0, 80), frame(0, 110, 70), frame(0, 175, 70),
                frame(10, 15, 150), frame(20, 80, 140)
            ])
            XCTAssertEqual(layout.totalSize, flow == .rows
                ? CGSize(width: 30, height: 220)
                : CGSize(width: 220, height: 30))
        }
    }
}

final class FixedTrackPositioningTest: XCTestCase {
    private struct Positioner: LayoutPositioning {}

    func testSpanningItemPreservesPointColumnWidths() throws {
        try checkPointTracks(flow: .rows)
    }

    func testSpanningItemPreservesPointRowHeights() throws {
        try checkPointTracks(flow: .columns)
    }

    private func checkPointTracks(flow: GridFlow) throws {
        func cell(_ fixed: Int, _ growing: Int) -> GridIndex {
            flow == .rows ? [fixed, growing] : [growing, fixed]
        }

        let elements = (0..<3).map { GridElement(AnyView(EmptyView()), id: AnyHashable($0)) }
        let cells = [
            ArrangedItem(gridElement: elements[0], startIndex: cell(0, 0), endIndex: cell(1, 0)),
            ArrangedItem(gridElement: elements[1], startIndex: cell(0, 1), endIndex: cell(0, 1)),
            ArrangedItem(gridElement: elements[2], startIndex: cell(1, 1), endIndex: cell(1, 1))
        ]
        let items = elements.indices.map { index -> PositionedItem in
            let length: CGFloat = index == 0 ? 200 : 10
            let size = flow == .rows ? CGSize(width: length, height: 10) : CGSize(width: 10, height: length)
            return PositionedItem(bounds: CGRect(origin: .zero, size: size), gridElement: elements[index])
        }

        for mode in [GridContentMode.scroll, .fill] {
            let task = PositioningTask(items: items,
                                       arrangement: LayoutArrangement(columnsCount: 2, rowsCount: 2, items: cells),
                                       boundingSize: CGSize(width: 200, height: 200),
                                       tracks: [.pt(50), .pt(50)], contentMode: mode, flow: flow)
            let layout = Positioner().reposition(task)

            // Measure each track independently of how the spanning item overflows.
            for (track, element) in elements.dropFirst().enumerated() {
                let bounds = try XCTUnwrap(layout[element]).bounds
                XCTAssertEqual(flow == .rows ? bounds.width : bounds.height, 50,
                               "\(mode) track \(track) must retain .pt(50)")
            }
        }
    }
}
