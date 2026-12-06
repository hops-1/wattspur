import SwiftUI
import WattspurCore
import WattspurKit

/// “Planned vs. ridden” on the iPhone and iPad (B-409, design “A” of B-402): the page in a sheet, and
/// the row that opens it from a ride and from a tour.
struct TourComparisonSheet: View {
    let input: TourComparisonInput
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            TourComparisonPage(input: input) { tour, ride, deviations in
                PhoneComparisonMap(tour: tour, ride: ride, deviations: deviations)
            }
            .navigationTitle("Planned vs. Ridden")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

/// On the page of a ride that followed a tour: one row that opens the comparison. Nothing without a
/// tour, or when the tour is gone or in the trash. Read once per ride in `.task` (rule 16).
struct TourComparisonRow: View {
    let rideID: UUID
    @Environment(PhoneLibrary.self) private var library
    @State private var input: TourComparisonInput?
    @State private var showing = false

    var body: some View {
        Group {
            if let input {
                Button { showing = true } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "point.topleft.down.to.point.bottomright.curvepath")
                            .font(.title3)
                            .foregroundStyle(.tint)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Planned vs. Ridden").font(.headline)
                            Text("Tour “\(input.tourName)”")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(14)
                    .background(.quinary, in: .rect(cornerRadius: 14))
                    .contentShape(.rect(cornerRadius: 14))
                }
                .buttonStyle(.plain)
                .accessibilityHint(Text("Shows where the ride left the tour"))
                .sheet(isPresented: $showing) { TourComparisonSheet(input: input) }
            }
        }
        .task(id: rideID) { input = library.tourComparisonInput(rideID: rideID) }
    }
}
