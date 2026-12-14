import SwiftUI
import WattspurCore
import WattspurKit

/// The ways around a bicycle tour (B-417), with what they take and how to remove them again: for the
/// way back when the ride leaves it, and with them how much of the tour is paved (B-421). A device
/// that does not record, the iPad, loads them for the surface alone.
struct TourRoadsSection: View {
    var tour: UUID
    var points: [PlannedTour.Point]
    @Environment(TourRoads.self) private var roads
    @State private var area: RoadArea?
    @State private var info: RoadDataStore.Info?
    /// Worked out off the main thread from the kept ways (B-421); `nil` without them or meanwhile.
    @State private var surface: TourSurface?
    @State private var isAnalysing = false

    var body: some View {
        Section {
            if case .loading(let done, let total) = roads.downloads[tour] {
                ProgressView(value: Double(done), total: Double(max(total, 1))) {
                    Text("Loading ways …")
                }
                Button("Cancel", systemImage: "xmark") { roads.cancel(tour) }
            } else if let info {
                LabeledContent {
                    Text(verbatim: info.bytes.formatted(.byteCount(style: .file)))
                } label: {
                    Label("Ways loaded", systemImage: "checkmark.circle.fill")
                }
                Button("Remove Ways", systemImage: "trash", role: .destructive) { roads.remove(tour) }
            } else if area?.isTooLarge == true {
                Text("This tour is too long to load its ways.")
                    .foregroundStyle(.secondary)
            } else {
                Button {
                    roads.load(tour, points: points)
                } label: {
                    LabeledContent {
                        if let area { Text("About \(area.typicalBytes.formatted(.byteCount(style: .file)))") }
                    } label: {
                        Label(records ? "Load for the Road" : "Load Ways", systemImage: "arrow.down.circle")
                    }
                }
            }
        } footer: {
            VStack(alignment: .leading, spacing: 4) {
                if case .failed(let failure) = roads.downloads[tour] {
                    Text(failure == .unreachable
                        ? "The server cannot be reached. Check your connection and try again."
                        : "The ways could not be loaded. Try again later.")
                        .foregroundStyle(.red)
                }
                if records {
                    Text("With the ways around the tour, Wattspur shows how much of it is paved, and a way back when you leave it. They stay on this iPhone and are removed after 30 days without use.")
                } else {
                    Text("With the ways around the tour, Wattspur shows how much of it is paved. They stay on this iPad and are removed after 30 days.")
                }
                Text(verbatim: RoadDownload.credit)
            }
        }
        .task(id: "\(tour)|\(points.count)|\(roads.changes)") {
            area = RoadArea(tour: points)
            info = roads.info(for: tour, points: points)
            surface = nil
            guard info != nil else { return }
            isAnalysing = true
            let store = roads.store, tour = tour, points = points
            let result = await Task.detached(priority: .userInitiated) {
                store.surfaceWays(for: tour, key: RoadArea.key(of: points)).map { TourSurface(tour: points, ways: $0) }
            }.value
            guard !Task.isCancelled else { return }
            surface = result
            isAnalysing = false
        }
        if info != nil, surface != nil || isAnalysing { surfaceSection }
    }

    private var records: Bool { RecordingAvailability.isSupported }

    private var surfaceSection: some View {
        Section {
            if let surface {
                let percents = surface.percents
                row("Paved", surface.paved, percents[0])
                row("Unpaved", surface.unpaved, percents[1])
                row("Not specified", surface.unknown, percents[2])
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity)
            }
        } header: {
            Text("Surface")
        } footer: {
            Text("An estimate from OpenStreetMap. Paved includes cobblestones.")
        }
    }

    private func row(_ title: LocalizedStringKey, _ metres: Double, _ percent: Int) -> some View {
        LabeledContent(title, value: "\(RideFormat.distance(metres)) · \(percent) %")
            .monospacedDigit()
    }
}
