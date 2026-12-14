import Foundation
import Testing
@testable import WattspurCore

@Suite("Curviness of a planned tour (B-419)")
struct TourCurvinessTests {
    private let metresPerDegree = 111_320.0

    /// Points given in metres east and north of an invented start.
    private func tour(_ points: [(x: Double, y: Double)]) -> [PlannedTour.Point] {
        let cosine = cos(51.8 * .pi / 180)
        return points.map {
            PlannedTour.Point(latitude: 51.8 + $0.y / metresPerDegree,
                              longitude: 10.5 + $0.x / (metresPerDegree * cosine))
        }
    }

    /// Half circles of `radius` one after the other, one point every `step` metres.
    private func serpentine(radius: Double, turns: Int, step: Double) -> [(x: Double, y: Double)] {
        let perTurn = max(3, Int((.pi * radius / step).rounded()))
        return (0..<turns).flatMap { turn in
            (0..<perTurn).map { i in
                let angle = .pi * Double(i) / Double(perTurn)
                let side: Double = turn.isMultiple(of: 2) ? 1 : -1
                return (x: Double(turn) * 2 * radius + radius * (1 - cos(angle)), y: side * radius * sin(angle))
            }
        }
    }

    @Test("A straight line is straight, however far apart its points are")
    func straight() throws {
        for step in [40.0, 500, 2000] {
            let points = tour(stride(from: 0, through: 4000, by: step).map { ($0, 0) })
            let perKm = try #require(TourCurviness.perKm(of: points))
            #expect(perKm < 1)
        }
    }

    @Test("Serpentines are very curvy, also with points as sparse as a planner sets them")
    func serpentines() throws {
        for step in [10.0, 40] {
            let perKm = try #require(TourCurviness.perKm(of: tour(serpentine(radius: 60, turns: 30, step: step))))
            #expect(Curviness(perKm: perKm) == .veryCurvy, "step \(step): \(perKm)")
        }
    }

    @Test("Too short a tour gives no figure")
    func short() {
        #expect(TourCurviness.perKm(of: tour([(0, 0), (800, 0)])) == nil)
        #expect(TourCurviness.perKm(of: tour([(0, 0)])) == nil)
        #expect(TourCurviness.perKm(of: []) == nil)
    }

    @Test("A jump is left out and impossible places are skipped")
    func gaps() throws {
        var points = tour([(0, 0), (1500, 0), (60_000, 0), (61_500, 0)])
        points.insert(PlannedTour.Point(latitude: 200, longitude: 10), at: 1)
        points.insert(PlannedTour.Point(latitude: .nan, longitude: 10), at: 2)
        let perKm = try #require(TourCurviness.perKm(of: points))
        #expect(perKm < 1)
    }
}
