//
//  ArrangingTest.swift
//  GridTests
//
//  Created by Denis Obukhov on 06.05.2020.
//  Copyright © 2020 Exyte. All rights reserved.
//

import XCTest
import SwiftUI

#if os(iOS) || os(watchOS) || os(tvOS)
@testable import Grid
#else
@testable import GridMac
#endif

class ArrangingTest: XCTestCase {
    
    private struct MockArranger: LayoutArranging {}
    private let arranger = MockArranger()
    private let gridElements = (0..<7).map { GridElement(AnyView(EmptyView()), id: AnyHashable($0)) }
    private let perfomanceGridElements = (0..<100).map { GridElement(AnyView(EmptyView()), id: AnyHashable($0)) }
    private lazy var spans: [GridSpan] = [
        [3, 1],
        [2, 2],
        [1, 1],
        [1, 1],
        [1, 2],
        [2, 3],
        [1, 3]
    ]
    private let fixedPerfomanceTracksCount = 4
    
    private lazy var perfomanceSpans: [GridSpan] = {
        srand48(0)
        let randomSpan = {
            return max(1, Int(drand48() * 100) % self.fixedPerfomanceTracksCount)
        }
        
        return perfomanceGridElements.map { _ in [randomSpan(), randomSpan()] }
    }()
    
    private lazy var arrangementsInfo: [ArrangementInfo] = gridElements.enumerated().map {
        ArrangementInfo(gridElement: $1, start: .default, span: spans[$0])
    }
    
    private lazy var perfomanceArrangementsInfo: [ArrangementInfo] = perfomanceGridElements.enumerated().map {
        ArrangementInfo(gridElement: $1, start: .default, span: perfomanceSpans[$0])
    }

    func testArrangementSparseRows() throws {
        let task = ArrangingTask(itemsInfo: arrangementsInfo,
                                 tracks: 4,
                                 flow: .rows,
                                 packing: .sparse)

        let arrangement = arranger.arrange(task: task)

        XCTAssertEqual(arrangement, LayoutArrangement(columnsCount: 4, rowsCount: 6, items: [
            ArrangedItem(gridElement: gridElements[0], startIndex: GridIndex.zero, endIndex: [2, 0]),
            ArrangedItem(gridElement: gridElements[1], startIndex: [0, 1], endIndex: [1, 2]),
            ArrangedItem(gridElement: gridElements[2], startIndex: [2, 1], endIndex: [2, 1]),
            ArrangedItem(gridElement: gridElements[3], startIndex: [3, 1], endIndex: [3, 1]),
            ArrangedItem(gridElement: gridElements[4], startIndex: [2, 2], endIndex: [2, 3]),
            ArrangedItem(gridElement: gridElements[5], startIndex: [0, 3], endIndex: [1, 5]),
            ArrangedItem(gridElement: gridElements[6], startIndex: [3, 3], endIndex: [3, 5])
        ]))
    }
    
    func testArrangementDenseRows() throws {
        let task = ArrangingTask(itemsInfo: arrangementsInfo,
                                 tracks: 4,
                                 flow: .rows,
                                 packing: .dense)

        let arrangement = arranger.arrange(task: task)
        
        XCTAssertEqual(arrangement, LayoutArrangement(columnsCount: 4, rowsCount: 6, items: [
            ArrangedItem(gridElement: gridElements[0], startIndex: GridIndex.zero, endIndex: [2, 0]),
            ArrangedItem(gridElement: gridElements[1], startIndex: [0, 1], endIndex: [1, 2]),
            ArrangedItem(gridElement: gridElements[2], startIndex: [3, 0], endIndex: [3, 0]),
            ArrangedItem(gridElement: gridElements[3], startIndex: [2, 1], endIndex: [2, 1]),
            ArrangedItem(gridElement: gridElements[4], startIndex: [3, 1], endIndex: [3, 2]),
            ArrangedItem(gridElement: gridElements[5], startIndex: [0, 3], endIndex: [1, 5]),
            ArrangedItem(gridElement: gridElements[6], startIndex: [2, 2], endIndex: [2, 4])
        ]))
    }

    func testPerformanceTaskUsesAll100PerformanceElements() {
        let task = ArrangingTask(itemsInfo: perfomanceArrangementsInfo,
                                 tracks: .init(repeating: .fr(1), count: fixedPerfomanceTracksCount),
                                 flow: .rows,
                                 packing: .sparse)

        XCTAssertEqual(task.itemsInfo.count, 100)
        guard task.itemsInfo.count == 100 else { return }

        // Both fixtures reuse numeric IDs, so compare the original elements' UUIDs.
        XCTAssertEqual(task.itemsInfo.map { $0.gridElement.debugID },
                       perfomanceGridElements.map { $0.debugID })
    }

    func testArrangementSparsePerformance() throws {
        let task = ArrangingTask(itemsInfo: perfomanceArrangementsInfo,
                                 tracks: .init(repeating: .fr(1), count: fixedPerfomanceTracksCount),
                                 flow: .rows,
                                 packing: .sparse)

        self.measure {
            _ = arranger.arrange(task: task)
        }
    }
    
    func testArrangementDensePerformance() throws {
        let task = ArrangingTask(itemsInfo: perfomanceArrangementsInfo,
                                 tracks: .init(repeating: .fr(1), count: fixedPerfomanceTracksCount),
                                 flow: .rows,
                                 packing: .dense)

        self.measure {
            _ = arranger.arrange(task: task)
        }
    }
}

extension ArrangingTest {
    func testOccupancySelection() {
        let item = arrangementsInfo[0]
        for count in [25, 100, 249, 250, 251, 500] {
            var task = ArrangingTask(itemsInfo: Array(repeating: item, count: count),
                                     tracks: 4, flow: .rows, packing: .sparse)
            XCTAssertFalse(task.usesHashedOccupancy)
            task.packing = .dense
            XCTAssertEqual(task.usesHashedOccupancy, [250, 251, 500].contains(count))
        }
    }

    func testLargeGridStartsAndSpans() {
        for flow in [GridFlow.rows, .columns] {
            let rows = flow == .rows
            func point(_ x: Int, _ y: Int) -> GridIndex { rows ? [x, y] : [y, x] }
            var items = (0..<250).map {
                ArrangementInfo(gridElement: GridElement(EmptyView(), id: AnyHashable($0)),
                                start: .default, span: [1, 1])
            }
            items[0].start = [0, 0]
            items[0].span = rows ? [7, 3] : [3, 7]
            items[1].start = [0, 0] // Collides and becomes the first automatic item.
            items[2].start = rows ? [0, nil] : [nil, 0]
            items[2].span = rows ? [5, 2] : [2, 5]
            items[3].start = rows ? [nil, 5] : [5, nil]
            items[3].span = rows ? [5, 1] : [1, 5]

            // Three frozen placements fill six tracks. The other 247 span one cell each.
            let ids = [0, 2, 3, 1] + Array(4..<250)
            for packing in [GridPacking.sparse, .dense] {
                let task = ArrangingTask(itemsInfo: items, tracks: 5, flow: flow, packing: packing)
                let result = arranger.arrange(task: task)
                XCTAssertEqual(result.columnsCount, rows ? 5 : 56)
                XCTAssertEqual(result.rowsCount, rows ? 56 : 5)
                XCTAssertEqual(result.items.map { $0.gridElement.id }, ids.map { Optional(AnyHashable($0)) })
                XCTAssertEqual(result.items.prefix(3).map { $0.startIndex }, [point(0, 0), point(0, 3), point(0, 5)])
                XCTAssertEqual(result.items.prefix(3).map { $0.endIndex }, [point(4, 2), point(4, 4), point(4, 5)])
                for (index, item) in result.items.dropFirst(3).enumerated() {
                    XCTAssertEqual(item.startIndex, point(index % 5, 6 + index / 5))
                    XCTAssertEqual(item.endIndex, item.startIndex)
                }
            }
        }
    }
}
