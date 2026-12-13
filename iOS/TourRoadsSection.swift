import SwiftUI
import WattspurCore
import WattspurKit

/// “Load for the Road” on the page of a bicycle tour (B-417): the ways around it, for the way back
/// when the ride leaves it, with what they take and how to remove them again.
struct TourRoadsSection: View {
    var tour: UUID
    var points: [PlannedTour.Point]
    @Environment(TourRoads.self) private var roads
    @State private var area: RoadArea?
    @State private var info: RoadDataStore.Info?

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
                        Label("Load for the Road", systemImage: "arrow.down.circle")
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
                Text("With the ways around the tour, Wattspur shows a way back when you leave it. They stay on this iPhone and are removed after 30 days without use.")
                Text(verbatim: RoadDownload.credit)
            }
        }
        .task(id: "\(tour)|\(points.count)|\(roads.changes)") {
            area = RoadArea(tour: points)
            info = roads.info(for: tour, points: points)
        }
    }
}
