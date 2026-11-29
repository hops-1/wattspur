import Foundation
import Testing
@testable import WattspurCore

/// The slope colours of a recorded ride (B-396). All rides are made up.
@Suite("Ride slope")
struct RideSlopeTests {
    /// A ride going north from an invented place, one sample a second, `spacing` metres apart.
    private static func ride(_ heights: [Double?], spacing: Double = 5) -> [RideSample] {
        heights.enumerated().map { index, height in
            RideSample(time: Double(index), latitude: 50 + Double(index) * spacing / 111_320, longitude: 9,
                       altitude: height, distance: Double(index) * spacing)
        }
    }

    /// 600 m up at 8 %, 600 m flat, 600 m down at 8 %.
    private static var upFlatDown: [Double?] {
        let up = (0..<120).map { 300 + Double($0) * 0.4 }
        let flat = [Double](repeating: 348, count: 120)
        let down = (1...120).map { 348 - Double($0) * 0.4 }
        return up + flat + down
    }

    @Test("An even climb has one colour on the map and in the chart")
    func evenClimb() throws {
        let samples = Self.ride((0..<200).map { 300 + Double($0) * 0.4 })
        let slope = RideSlope(samples: samples)
        #expect(slope.hasSlope)
        #expect(slope.stretches.map(\.band) == [.climb])
        #expect(abs(try #require(slope.grade(atDistanceKm: 0.5)) - 8) < 0.2)
        let points = RideSeries.chartPoints(from: samples, bins: 50)
        let pieces = slope.pieces(of: points)
        #expect(pieces.map(\.band) == [.climb])
        #expect(pieces.first?.points == points)
    }

    @Test("Up, flat and down give pieces in order that share their ends")
    func upFlatDown() {
        let samples = Self.ride(Self.upFlatDown)
        let slope = RideSlope(samples: samples)
        let bands = slope.stretches.map(\.band)
        #expect(bands.first == .climb && bands.last == .downhill && bands.contains(.flat))
        for (a, b) in zip(slope.stretches, slope.stretches.dropFirst()) {
            #expect(a.latitude.last == b.latitude.first)
        }
        let pieces = slope.pieces(of: RideSeries.chartPoints(from: samples, bins: 100))
        #expect(pieces.first?.band == .climb && pieces.last?.band == .downhill)
        #expect(pieces.map(\.id) == Array(pieces.indices))
        for (a, b) in zip(pieces, pieces.dropFirst()) { #expect(a.points.last == b.points.first) }
    }

    @Test("A single jump in the heights makes no steep stretch")
    func jump() {
        var heights = [Double?](repeating: 300, count: 200)
        heights[100] = 360
        #expect(RideSlope(samples: Self.ride(heights)).stretches.map(\.band) == [.flat])
    }

    @Test("Without heights there is no slope")
    func noHeights() {
        let samples = Self.ride([Double?](repeating: nil, count: 50))
        let slope = RideSlope(samples: samples)
        #expect(!slope.hasSlope)
        #expect(slope.pieces(of: RideSeries.chartPoints(from: samples, bins: 10)).isEmpty)
    }

    @Test("A pause breaks the line, and the chart over time too")
    func pause() {
        let first = Self.ride((0..<100).map { 300 + Double($0) * 0.4 })
        let second = first.map { sample in
            var later = sample
            later.time += 2000
            later.distance = (sample.distance ?? 0) + 500
            later.altitude = (sample.altitude ?? 0) + 40
            return later
        }
        let slope = RideSlope(samples: first + second)
        #expect(slope.stretches.count >= 2)
        let points = RideSeries.chartPoints(from: first + second, axis: .time, bins: 100)
        let pieces = slope.pieces(of: points)
        #expect(Set(pieces.map(\.segment)) == [0, 1])
        for piece in pieces { #expect(piece.points.allSatisfy { $0.segment == piece.segment }) }
    }

    @Test("The route of a ride gives the same steps as its samples")
    func fromRoute() {
        let samples = Self.ride(Self.upFlatDown)
        let route = RideExchange.Route(
            rideID: UUID(),
            segments: [RideExchange.Route.Segment(latitude: samples.compactMap(\.latitude),
                                                  longitude: samples.compactMap(\.longitude),
                                                  altitude: samples.map(\.altitude),
                                                  distance: samples.compactMap(\.distance))])
        let slope = RideSlope(route: route)
        #expect(slope.stretches == RideSlope(samples: samples).stretches)
        let pieces = slope.pieces(of: route)
        #expect(pieces.first?.band == .climb && pieces.last?.band == .downhill)
        #expect(pieces.reduce(0) { $0 + $1.points.count - 1 } == samples.count - 1)
    }
}
