import SwiftUI
import WattspurCore
import WattspurKit

/// “Planned vs. ridden” on the Mac (B-409, design “A” of B-402): the page in a sheet with a Close
/// button, opened from a ride that followed a tour and from the tour.
struct TourComparisonSheet: View {
    let input: TourComparisonInput
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Planned vs. Ridden").font(.headline)
                Spacer()
                Button("Close") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            Divider()
            TourComparisonPage(input: input) { tour, ride, deviations in
                TourComparisonMapView(tour: tour, ride: ride, deviations: deviations)
            }
        }
        .frame(minWidth: 620, idealWidth: 720, minHeight: 640, idealHeight: 780)
    }
}
