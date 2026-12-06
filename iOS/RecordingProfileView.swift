import Charts
import SwiftUI
import WattspurCore

/// The height or speed profile of the ride so far (B-277), growing while recording. One swipe away
/// from the figures, in portrait below the map and in landscape in the bar on the left. The choice
/// between height and speed is remembered. While navigating a tour with heights, the height profile
/// goes on in grey with what is still to ride (B-408).
struct RecordingProfileView: View {
    var recording: RideRecording
    /// The heights of the navigated tour and the metres of it still to ride.
    var tourHeights: TourHeights?
    var remaining: Double?
    var compact = false
    @AppStorage(PhoneSettingsKey.recordingProfileKind) private var kind: RecordingProfile.Kind = .elevation

    var body: some View {
        // Worked out once per drawing, from at most 150 points (RecordingProfile), so a long ride
        // stays as light as a short one.
        let points = RecordingProfile.points(recording, kind: kind)
        let ahead = ahead(after: points)
        VStack(alignment: .leading, spacing: compact ? 6 : 8) {
            Picker("Profile", selection: $kind) {
                Text("Altitude").tag(RecordingProfile.Kind.elevation)
                Text("Speed").tag(RecordingProfile.Kind.speed)
            }
            .pickerStyle(.segmented)
            .controlSize(compact ? .small : .regular)
            if points.count < 2, ahead.isEmpty {
                let planned = plannedAltitude
                if planned.isEmpty {
                    Text("The profile appears after the first few hundred metres.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    // Speed has nothing to show yet, but the tour's altitude does (B-408 follow-up).
                    chart([], ahead: planned, shows: .elevation)
                    Text("Planned altitude. The speed profile appears after the first few hundred metres.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            } else {
                chart(points, ahead: ahead)
            }
        }
    }

    private func ahead(after points: [RecordingProfile.Point]) -> [RecordingProfile.Point] {
        guard kind == .elevation, let tourHeights, let remaining else { return [] }
        return tourHeights.ahead(remaining: remaining, ridden: recording.distance, after: points)
    }

    /// The altitude of the navigated tour, for the speed page before any speed was recorded: the
    /// grey profile as on the altitude page. Empty on the altitude page, without heights, and once
    /// a speed profile exists.
    private var plannedAltitude: [RecordingProfile.Point] {
        guard kind == .speed, let tourHeights, let remaining else { return [] }
        return tourHeights.ahead(remaining: remaining, ridden: recording.distance, after: [])
    }

    /// One point of the chart: km and metres or km/h.
    private struct Plotted: Identifiable {
        let km: Double
        let value: Double
        var id: Double { km }
    }

    private func plotted(_ points: [RecordingProfile.Point], as shown: RecordingProfile.Kind) -> [Plotted] {
        points.map { Plotted(km: $0.distance / 1000, value: shown == .speed ? $0.value * 3.6 : $0.value) }
    }

    /// The chart of the page's kind, or of another one (`shows`), e.g. the planned altitude on the
    /// speed page.
    private func chart(_ points: [RecordingProfile.Point], ahead: [RecordingProfile.Point],
                       shows: RecordingProfile.Kind? = nil) -> some View {
        let shown = shows ?? kind
        let ridden = plotted(points, as: shown)
        let coming = plotted(ahead, as: shown)
        let domain = Self.domain((ridden + coming).map(\.value), speed: shown == .speed)
        return Chart {
            // The grey part first, so the ridden line lies on top where they meet.
            marks(coming, series: "ahead", color: Color(.systemGray), domain: domain)
            marks(ridden, series: "ridden", color: .track, domain: domain)
        }
        .chartYScale(domain: domain)
        .chartXAxisLabel(position: .bottom, alignment: .trailing) { Text(verbatim: "km") }
        .chartYAxisLabel { Text(verbatim: shown == .elevation ? "m" : "km/h") }
        .accessibilityLabel(accessibilityTitle(showsAhead: !coming.isEmpty, shown: shown))
    }

    @ChartContentBuilder
    private func marks(_ points: [Plotted], series: String, color: Color,
                       domain: ClosedRange<Double>) -> some ChartContent {
        ForEach(points) { point in
            AreaMark(x: .value("Distance", point.km), yStart: .value("Base", domain.lowerBound),
                     yEnd: .value("Value", point.value), series: .value("Part", series))
                .foregroundStyle(color.opacity(0.18))
            LineMark(x: .value("Distance", point.km), y: .value("Value", point.value),
                     series: .value("Part", series))
                .foregroundStyle(color)
                .lineStyle(StrokeStyle(lineWidth: 2))
        }
    }

    private func accessibilityTitle(showsAhead: Bool, shown: RecordingProfile.Kind) -> Text {
        if showsAhead, shown == .elevation, kind == .speed { return Text("Altitude profile of the planned tour") }
        if showsAhead { return Text("Altitude profile of the ride so far and of the route ahead") }
        return Text(shown == .elevation ? "Altitude profile of the ride so far" : "Speed profile of the ride so far")
    }

    /// Some room above and below, and at least 20 m or 10 km/h, so a flat ride stays flat; speed from 0.
    private static func domain(_ values: [Double], speed: Bool) -> ClosedRange<Double> {
        let low = values.min() ?? 0
        let high = values.max() ?? 1
        let span = max(high - low, speed ? 10 : 20)
        let bottom = speed ? 0 : low - span * 0.1
        return bottom...(max(high, bottom + span) + span * 0.1)
    }
}
