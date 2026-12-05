import Foundation

/// The height or speed profile of the recording so far (B-277), over the distance, for the small chart
/// on the recording screen. At most `bins` points however long the ride is, so the chart stays light
/// after hours: each point is the mean of the values in its stretch of the distance.
public enum RecordingProfile {
    public enum Kind: String, CaseIterable, Sendable {
        case elevation, speed
    }

    public struct Point: Sendable, Equatable, Identifiable {
        /// Metres from the start.
        public var distance: Double
        /// Metres above sea level, or metres per second.
        public var value: Double
        public var id: Double { distance }
    }

    public static let defaultBins = 150

    /// The profile of `recording`; empty until there are values. Pauses leave no gap in the distance
    /// (the distance does not grow while paused).
    public static func points(_ recording: RideRecording, kind: Kind, bins: Int = defaultBins) -> [Point] {
        let total = recording.distance
        var sums = [Double](repeating: 0, count: max(bins, 1))
        var counts = [Int](repeating: 0, count: max(bins, 1))
        for segment in recording.segments {
            for point in segment {
                let value: Double?
                switch kind {
                case .elevation: value = point.fix.altitude
                case .speed: value = point.fix.speed
                }
                guard let value else { continue }
                let index = total > 0 ? min(sums.count - 1, Int(point.distance / total * Double(sums.count))) : 0
                sums[index] += value
                counts[index] += 1
            }
        }
        let width = total / Double(sums.count)
        return sums.indices.compactMap { index in
            guard counts[index] > 0 else { return nil }
            return Point(distance: (Double(index) + 0.5) * width, value: sums[index] / Double(counts[index]))
        }
    }
}

/// The heights of a planned tour over its length, for the part of the elevation profile that is still
/// to ride while navigating (B-408).
public struct TourHeights: Sendable, Equatable {
    /// Metres along the line of the points with a height, and their smoothed heights.
    private let distances: [Double]
    private let heights: [Double]
    /// Metres of the whole line.
    private let length: Double

    /// `nil` for a tour with fewer than two heights.
    public init?(points: [PlannedTour.Point]) {
        let along = PlannedTour.distances(of: points)
        var distances: [Double] = [], heights: [Double] = []
        for (index, point) in points.enumerated() {
            guard let altitude = point.altitude else { continue }
            distances.append(along[index])
            heights.append(altitude)
        }
        guard heights.count >= 2 else { return nil }
        self.distances = distances
        // Smoothed like the profile of the tour's detail, so single outliers do not show.
        self.heights = RouteSlope.smoothed(heights)
        length = along.last ?? 0
    }

    /// The profile of the last `remaining` metres of the tour, placed behind the `ridden` metres of
    /// the recording. It is moved up or down so that it begins at the height of the last point of
    /// `recorded`, the profile so far, and starts at that point, so both lines meet; without one the
    /// heights are those of the tour. Empty once nothing is left.
    public func ahead(remaining: Double, ridden: Double, after recorded: [RecordingProfile.Point],
                      bins: Int = RecordingProfile.defaultBins) -> [RecordingProfile.Point] {
        let start = max(0, length - remaining)
        let span = (distances.last ?? 0) - start
        guard span > 0, bins > 0 else { return [] }
        let shift = recorded.last.map { $0.value - height(at: start) } ?? 0
        var result: [RecordingProfile.Point] = []
        // The profile so far ends in the middle of its last stretch, a little short of `ridden`.
        if let last = recorded.last, last.distance < ridden { result.append(last) }
        // Evenly spaced, however far apart the points of the tour are.
        for index in 0...bins {
            let done = span * Double(index) / Double(bins)
            result.append(RecordingProfile.Point(distance: ridden + done, value: height(at: start + done) + shift))
        }
        return result
    }

    /// The height at a distance along the line, between two points in a straight line.
    private func height(at along: Double) -> Double {
        var low = 0, high = distances.count
        while low < high {
            let mid = (low + high) / 2
            if distances[mid] <= along { low = mid + 1 } else { high = mid }
        }
        if low == 0 { return heights[0] }
        if low == distances.count { return heights[low - 1] }
        let span = distances[low] - distances[low - 1]
        let share = span > 0 ? (along - distances[low - 1]) / span : 0
        return heights[low - 1] + (heights[low] - heights[low - 1]) * share
    }
}
