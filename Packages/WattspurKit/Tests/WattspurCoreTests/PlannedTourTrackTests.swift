import Foundation
import Testing
@testable import WattspurCore

/// The linked spot (B-392) and the slope colours (B-394) of a planned tour. All lines are made up.
@Suite("Planned tour track")
struct PlannedTourTrackTests {
    /// A line going north from an invented place, one point every `spacing` metres with the heights given.
    private static func line(_ heights: [Double?], spacing: Double = 50) -> [PlannedTour.Point] {
        heights.enumerated().map { index, height in
            PlannedTour.Point(latitude: 50 + Double(index) * spacing / 111_320, longitude: 9, altitude: height)
        }
    }

    /// `count` points climbing `grade` percent.
    private static func slope(_ grade: Double, count: Int = 21, from start: Double = 300) -> [PlannedTour.Point] {
        line((0..<count).map { start + Double($0) * 50 * grade / 100 })
    }

    @Test("The steps start at -3, 3, 6, 10 and 15 percent")
    func bands() {
        let cases: [(Double, RouteSlope.Band)] = [
            (-12, .downhill), (-3.01, .downhill), (-3, .flat), (0, .flat), (2.99, .flat), (3, .gentle),
            (5.99, .gentle), (6, .climb), (9.99, .climb), (10, .steep), (14.99, .steep), (15, .severe), (40, .severe),
        ]
        for (grade, band) in cases { #expect(RouteSlope.Band(grade: grade) == band, "\(grade) %") }
    }

    @Test("An even climb has one colour and its grade everywhere")
    func evenClimb() throws {
        let points = Self.slope(8)
        let track = PlannedTourTrack(points: points)
        #expect(abs(track.length - 1000) < 5)
        #expect(track.hasSlope)
        #expect(track.stretches.map(\.band) == [.climb])
        #expect(track.stretches.first?.latitude.count == points.count)
        for metres in [0.0, 333, 500, 990] {
            let grade = try #require(track.grade(atDistance: metres))
            #expect(abs(grade - 8) < 0.2, "at \(metres) m")
        }
    }

    @Test("Up, flat and down make three pieces that share their ends")
    func threePieces() {
        let up = (0..<20).map { 300 + Double($0) * 4 }          // 8 %
        let flat = [Double](repeating: 376, count: 20)
        let down = (1...20).map { 376 - Double($0) * 4 }
        let track = PlannedTourTrack(points: Self.line(up + flat + down))
        let bands = track.stretches.map(\.band)
        #expect(bands.first == .climb && bands.last == .downhill && bands.contains(.flat))
        for (a, b) in zip(track.stretches, track.stretches.dropFirst()) {
            #expect(a.latitude.last == b.latitude.first && a.longitude.last == b.longitude.first)
            #expect(a.band != b.band)
        }
        #expect(track.stretches.reduce(0) { $0 + $1.latitude.count - 1 } == 59)

        let pieces = track.profilePieces()
        #expect(pieces.first?.band == .climb && pieces.last?.band == .downhill)
        #expect(pieces.map(\.id) == Array(pieces.indices))
        for (a, b) in zip(pieces, pieces.dropFirst()) { #expect(a.points.last == b.points.first) }
        #expect(pieces.first?.points.first?.distance == 0)
        #expect(abs((pieces.last?.points.last?.distance ?? 0) - track.length) < 0.001)
    }

    @Test("A single jump in the heights makes no steep stretch")
    func jump() {
        var heights = [Double?](repeating: 300, count: 40)
        heights[20] = 360
        let track = PlannedTourTrack(points: Self.line(heights))
        #expect(track.stretches.map(\.band) == [.flat])
    }

    @Test("Without heights there is one piece without colour and no grade")
    func noHeights() throws {
        let track = PlannedTourTrack(points: Self.line([Double?](repeating: nil, count: 10)))
        #expect(!track.hasSlope)
        #expect(track.stretches.map(\.band) == [nil])
        #expect(track.profilePieces().isEmpty)
        let spot = try #require(track.spot(atDistance: 100))
        #expect(spot.altitude == nil && spot.grade == nil)
    }

    @Test("A part without heights stays without colour")
    func someHeights() {
        let heights: [Double?] = (0..<20).map { 300 + Double($0) * 4 } + [Double?](repeating: nil, count: 20)
        let track = PlannedTourTrack(points: Self.line(heights))
        #expect(track.stretches.map(\.band) == [.climb, nil])
    }

    @Test("A distance gives the place between two points; far beyond the ends gives none")
    func spotAtDistance() throws {
        let track = PlannedTourTrack(points: Self.slope(4))
        let spot = try #require(track.spot(atDistance: 125))
        #expect(abs(spot.distance - 125) < 0.001)
        #expect(abs(spot.latitude - (50 + 125 / 111_320.0)) < 0.00001)
        #expect(abs(try #require(spot.altitude) - 305) < 0.1)
        #expect(abs(try #require(spot.grade) - 4) < 0.2)
        #expect(track.spot(atDistance: -20)?.distance == 0)
        #expect(track.spot(atDistance: track.length + 20)?.distance == track.length)
        #expect(track.spot(atDistance: -100) == nil)
        #expect(track.spot(atDistance: track.length + 100) == nil)
    }

    @Test("A position beside the line finds the foot on it and the way there")
    func spotNearest() throws {
        let track = PlannedTourTrack(points: Self.slope(4))
        // 30 m east of the place 480 m up the line.
        let east = 30 / (111_320 * cos(50 * Double.pi / 180))
        let found = try #require(track.spot(nearestToLatitude: 50 + 480 / 111_320.0, longitude: 9 + east))
        #expect(abs(found.metres - 30) < 1)
        #expect(abs(found.spot.distance - 480) < 2)
        #expect(abs(found.spot.longitude - 9) < 0.000001)
        // Far behind the end: the end.
        let end = try #require(track.spot(nearestToLatitude: 50.5, longitude: 9))
        #expect(abs(end.spot.distance - track.length) < 0.001)
    }

    @Test("A distance and the position there lead to each other")
    func roundTrip() throws {
        let track = PlannedTourTrack(points: Self.slope(6, count: 40))
        for metres in [10.0, 777, 1500] {
            let there = try #require(track.spot(atDistance: metres))
            let back = try #require(track.spot(nearestToLatitude: there.latitude, longitude: there.longitude))
            #expect(abs(back.spot.distance - metres) < 1 && back.metres < 1)
        }
    }

    @Test("An empty tour and a tour of one point answer without a crash")
    func tiny() {
        let empty = PlannedTourTrack(points: [])
        #expect(empty.isEmpty && empty.length == 0 && empty.stretches.isEmpty && !empty.hasSlope)
        #expect(empty.spot(atDistance: 0) == nil && empty.spot(nearestToLatitude: 50, longitude: 9) == nil)
        let one = PlannedTourTrack(points: Self.line([300]))
        #expect(one.stretches.isEmpty && one.profilePieces().isEmpty)
        #expect(one.spot(atDistance: 0)?.altitude == 300)
        #expect(one.spot(nearestToLatitude: 50, longitude: 9)?.spot.distance == 0)
    }
}
