#if os(iOS)
import SwiftUI
import UIKit
import XCTest
import Grid

private enum Probe: CaseIterable {
    case parent, grid, first, second
}

private struct Frames: PreferenceKey {
    static var defaultValue: [Probe: CGRect] { [:] }

    static func reduce(value: inout [Probe: CGRect], nextValue: () -> [Probe: CGRect]) {
        value.merge(nextValue()) { _, new in new }
    }
}

private extension View {
    func measure(_ probe: Probe) -> some View {
        background(GeometryReader { proxy in
            Color.clear.preference(key: Frames.self, value: [probe: proxy.frame(in: .named("fixture"))])
        })
    }
}

private final class Proposal: ObservableObject {
    @Published var length: CGFloat = 300
    var frames = Frames.defaultValue
}

private struct Fixture: View {
    @ObservedObject var proposal: Proposal
    let flow: GridFlow
    let external: Bool

    var body: some View {
        let grid = Grid(tracks: 1, contentMode: .fill, flow: flow, spacing: 0) {
            Color.red.frame(width: 40, height: 40).measure(.first)
            Color.blue.frame(width: 40, height: 40).measure(.second)
        }.measure(.grid)

        Group {
            if external {
                ScrollView(flow == .rows ? .vertical : .horizontal) { grid }
            } else {
                grid
            }
        }
        .frame(width: flow == .rows ? 120 : proposal.length,
               height: flow == .rows ? proposal.length : 120)
        .measure(.parent)
        .coordinateSpace(name: "fixture")
        .onPreferenceChange(Frames.self) { proposal.frames = $0 }
    }
}

private struct Sample: CustomStringConvertible {
    let parent: CGSize
    let grid: CGSize
    let pitch: CGFloat

    var description: String { "parent=\(parent) grid=\(grid) pitch=\(pitch)" }

    init?(_ frames: Frames.Value, flow: GridFlow) {
        guard let parent = frames[.parent], let grid = frames[.grid],
              let a = frames[.first], let b = frames[.second] else { return nil }
        self.parent = parent.size
        self.grid = grid.size
        pitch = flow == .rows ? b.midY - a.midY : b.midX - a.midX
    }
}

@MainActor
private final class Harness {
    let proposal = Proposal()
    let flow: GridFlow
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 360, height: 360))
    let host: UIHostingController<Fixture>

    init(_ flow: GridFlow, external: Bool = false) {
        self.flow = flow
        host = UIHostingController(rootView: Fixture(proposal: proposal, flow: flow, external: external))
        window.rootViewController = host
        window.isHidden = false
        window.layoutIfNeeded()
    }

    func sample(_ length: CGFloat) async throws -> Sample {
        proposal.length = length
        let expected = flow == .rows ? CGSize(width: 120, height: length) : CGSize(width: length, height: 120)
        var previous = Frames.defaultValue
        var repeats = 0
        // Wait for this proposal and both placed children. Never wait for the asserted Grid size.
        let deadline = ProcessInfo.processInfo.systemUptime + 5
        repeat {
            await withCheckedContinuation { continuation in
                DispatchQueue.main.async { continuation.resume() }
            }
            host.view.setNeedsLayout()
            host.view.layoutIfNeeded()
            let frames = proposal.frames
            repeats = frames == previous ? repeats + 1 : 0
            previous = frames
            if repeats >= 3, let result = Sample(frames, flow: flow),
               result.parent == expected, result.pitch > 0 {
                print("A07 \(flow) external=\(host.rootView.external) \(result)")
                return result
            }
        } while ProcessInfo.processInfo.systemUptime < deadline
        print("A07 timeout for \(flow) \(expected): \(previous)")
        throw NSError(domain: "A07", code: 1, userInfo: [
            NSLocalizedDescriptionKey: "Layout did not settle for \(flow) \(expected): \(previous)"
        ])
    }
}

final class A07Tests: XCTestCase {
    @MainActor func testRowsRecoverFill() async throws { try await checkResize(.rows) }
    @MainActor func testColumnsRecoverFill() async throws { try await checkResize(.columns) }

    @MainActor private func checkResize(_ flow: GridFlow) async throws {
        let harness = Harness(flow)
        defer { harness.window.isHidden = true }
        let initial = try await harness.sample(300)
        XCTAssertEqual(initial.grid, initial.parent, initial.description)
        XCTAssertEqual(initial.pitch, 150, accuracy: 0.5, initial.description)
        // Exercise the same mounted Grid without specifying a sizing policy at 12 pt.
        let small = try await harness.sample(12)
        let restored = try await harness.sample(300)
        let trace = "initial \(initial), small \(small), restored \(restored)"
        XCTAssertEqual(restored.grid, restored.parent, trace)
        XCTAssertEqual(restored.pitch, 150, accuracy: 0.5, trace)

        // Keep the same host through an ordinary resize and a second fallback cycle.
        for length: CGFloat in [240, 12, 180] {
            let next = try await harness.sample(length)
            if length == 12 {
                XCTAssertEqual(next.grid, small.grid, next.description)
                XCTAssertEqual(next.pitch, small.pitch, accuracy: 0.5, next.description)
            } else {
                XCTAssertEqual(next.grid, next.parent, next.description)
                XCTAssertEqual(next.pitch, length / 2, accuracy: 0.5, next.description)
            }
        }
    }

    @MainActor func testExternalScrollView() async throws {
        for flow in [GridFlow.rows, .columns] {
            let harness = Harness(flow, external: true)
            defer { harness.window.isHidden = true }
            let result = try await harness.sample(300)
            XCTAssertEqual(result.grid, flow == .rows ? CGSize(width: 120, height: 80)
                                                      : CGSize(width: 80, height: 120), result.description)
            XCTAssertEqual(result.pitch, 40, accuracy: 0.5, result.description)
        }
    }
}
#endif
