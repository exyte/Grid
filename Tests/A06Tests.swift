import struct SwiftUI.Text
import protocol SwiftUI.View
import XCTest
@testable import Grid

final class A06Tests: XCTestCase {
    private struct Model: Identifiable {
        let id: String
    }

    @MainActor
    func testIdentifiableCellKeepsID() throws {
        try checkIdentity(children: 1) { models in
            Grid(models) { model in Text(model.id) }.itemsBuilder()
        }
    }

    @MainActor
    func testExplicitKeyKeepsDistinctSiblingIDs() throws {
        try checkIdentity(children: 2) { models in
            Grid(models.map(\.id), id: \.self) { key in
                Text("Title \(key)")
                Text("Detail \(key)")
            }.itemsBuilder()
        }
    }

    @MainActor
    func testNestedGroupChildKeysAreScopedToParent() throws {
        try checkIdentity(children: 2) { models in
            Grid(models) { model in
                GridGroup(["title", "detail"], id: \.self) { role in
                    Text("\(model.id) \(role)")
                }
            }.itemsBuilder()
        }
    }

    @MainActor
    func testGroupInsideStaticGridKeepsDistinctSiblingIDs() throws {
        try checkIdentity(children: 2) { models in
            Grid(tracks: 1) {
                GridGroup(models) { model in
                    Text("Title \(model.id)")
                    Text("Detail \(model.id)")
                }
            }.itemsBuilder()
        }
    }

    private struct Key: Hashable {
        let value: Int
        func hash(into hasher: inout Hasher) { hasher.combine(0) }
    }

    private struct Row {
        let primary: Key
        let alternate: Key
    }

    @MainActor
    func testExplicitKeyUsesEqualityAndKeyPath() throws {
        let rows = [1, 2].map { Row(primary: Key(value: $0), alternate: Key(value: $0)) }
        let cells = Grid(rows, id: \.primary) { _ in Text("Cell").id(0) }.itemsBuilder()
        let alternate = Grid(rows, id: \.alternate) { _ in Text("Cell").id(0) }.itemsBuilder()
        XCTAssertEqual(Set(cells).count, 2)
        XCTAssertNotEqual(try XCTUnwrap(cells.first?.id), try XCTUnwrap(alternate.first?.id))
    }

    @MainActor
    func testNestedKeysFollowChildOrderAlongsidePlainCell() throws {
        let parents = [Model(id: "A"), Model(id: "B")]
        func build(_ keys: [Int]) throws -> [AnyHashable] {
            try Grid(parents, id: \.id) { model in
                Text(model.id)
                GridGroup(keys, id: \.self) { key in Text(String(key)) }
            }.itemsBuilder().map { try XCTUnwrap($0.id) }
        }
        let before = try build([0, 1])
        let after = try build([1, 0])
        XCTAssertEqual(Set(before).count, 6)
        XCTAssertEqual(after.count, 6)
        for start in [0, 3] {
            let group = before.dropFirst(start).prefix(3)
            XCTAssertEqual(Array(after.dropFirst(start).prefix(3)),
                           Array(group.prefix(1)) + Array(group.dropFirst().reversed()))
        }
    }

    @MainActor
    func testRangeKeepsGlobalPositionsAcrossLowerBoundChanges() throws {
        func ids(_ range: Range<Int>) throws -> [AnyHashable] {
            try Grid(range) { index in
                Text(String(index))
                Text("Detail")
            }.itemsBuilder().map { try XCTUnwrap($0.id) }
        }
        let original = try ids(0..<2)
        XCTAssertEqual(Set(original).count, 4)
        XCTAssertEqual(try ids(5..<7), original)
    }

    @MainActor
    func testRepeatedExplicitKeysKeepDistinctSiblingIDs() throws {
        func ids(_ keys: [String]) throws -> [AnyHashable] {
            try Grid(keys, id: \.self) { key in
                Text(key)
                Text("Detail")
            }.itemsBuilder().map { try XCTUnwrap($0.id) }
        }
        let repeated = try ids(["A", "A"])
        XCTAssertEqual(repeated.count, 4)
        XCTAssertEqual(Set(repeated).count, 4)
        let interleaved = try ids(["A", "B", "A"])
        let b = try ids(["B"])
        XCTAssertEqual(interleaved, Array(repeated.prefix(2)) + b + Array(repeated.suffix(2)))
    }

    @MainActor
    func testRepeatedIdentifiableKeysScopePlainAndNestedChildren() throws {
        let models = [Model(id: "A"), Model(id: "A")]
        let cells = Grid(models) { model in
            Text(model.id)
            GridGroup(["title", "detail"], id: \.self) { role in Text(role) }
        }.itemsBuilder()
        let ids = try cells.map { try XCTUnwrap($0.id) }
        XCTAssertEqual(ids.count, 6)
        XCTAssertEqual(Set(ids).count, 6)
    }

    @MainActor
    func testConditionalFirstSiblingDoesNotChangeOtherModel() throws {
        func ids(_ expanded: Bool) throws -> [AnyHashable] {
            try Grid([Model(id: "A"), Model(id: "B")]) { model in
                if expanded && model.id == "A" {
                    Text("Extra")
                }
                Text(model.id)
            }.itemsBuilder().map { try XCTUnwrap($0.id) }
        }
        let before = try ids(false)
        let after = try ids(true)
        XCTAssertEqual(before.count, 2)
        XCTAssertEqual(after.count, 3)
        XCTAssertEqual(before.last, after.last)
    }

    @MainActor
    private func checkIdentity(children: Int, build: ([Model]) -> [GridElement]) throws {
        let a = Model(id: "A")
        let b = Model(id: "B")
        let c = Model(id: "C")

        // The fixtures emit a fixed number of children per model in declaration order.
        // Compare opaque IDs in that order, without assuming how Grid encodes them.
        func snapshot(_ models: [Model]) throws -> [String: [AnyHashable]] {
            let ids = try build(models).map { try XCTUnwrap($0.id) }
            let order = models.map(\.id)
            XCTAssertEqual(ids.count, models.count * children, "Child count for \(order)")
            XCTAssertEqual(Set(ids).count, ids.count, "Duplicate IDs for \(order): \(ids)")
            var result = [String: [AnyHashable]]()
            for (index, key) in order.enumerated() {
                result[key] = Array(ids.dropFirst(index * children).prefix(children))
            }
            return result
        }

        let original = try snapshot([a, b])
        let reordered = try snapshot([b, a])
        let inserted = try snapshot([c, a, b])
        for key in [a.id, b.id] {
            XCTAssertEqual(reordered[key], original[key], "Reorder changed IDs for \(key)")
            XCTAssertEqual(inserted[key], original[key], "Insertion changed IDs for \(key)")
        }
    }
}
