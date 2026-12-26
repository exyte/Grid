import struct SwiftUI.Text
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
