import SwiftUI
import WattspurKit

/// The words and symbols for the kind of a planned tour (B-398): bicycle, car or motorcycle.
enum PlannedTourKind {
    static func name(_ kind: BikeKind) -> String {
        switch kind {
        case .car: String(localized: "Car")
        case .motorcycle: String(localized: "Motorcycle")
        case .bike, .mountain, .road, .gravel, .cargo, .scooter, .runningShoe: String(localized: "Bicycle")
        }
    }

    static func symbol(_ kind: BikeKind) -> String {
        switch kind {
        case .car: "car"
        case .motorcycle: "motorcycle"
        case .bike, .mountain, .road, .gravel, .cargo, .scooter, .runningShoe: "bicycle"
        }
    }

    /// The kind preselected in a question: a car where vehicles are shown, else a bicycle.
    static func suggestion(for sport: Sport) -> BikeKind { sport == .vehicle ? .car : .bike }
}

/// Bicycle, car or motorcycle side by side.
struct PlannedTourKindPicker: View {
    @Binding var kind: BikeKind

    var body: some View {
        Picker("Type", selection: $kind) {
            ForEach(PlannedTour.kinds) { kind in
                Text(verbatim: PlannedTourKind.name(kind)).tag(kind)
            }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
    }
}

/// “Which type?” (B-398): asked once for the planned tours without times of an import, when there are
/// vehicles in the library. The same on the Mac, iPad and iPhone.
struct TourKindSheet: View {
    let question: ImportFlow.TourKindQuestion
    let onChoose: (BikeKind) -> Void
    let onCancel: () -> Void
    @State private var kind: BikeKind

    /// At most this many names are listed; the rest is counted.
    private static let listedNames = 3

    init(question: ImportFlow.TourKindQuestion, suggestedKind: BikeKind,
         onChoose: @escaping (BikeKind) -> Void, onCancel: @escaping () -> Void) {
        self.question = question
        self.onChoose = onChoose
        self.onCancel = onCancel
        _kind = State(initialValue: suggestedKind)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Which Type of Tour?")
                .font(.title3.weight(.semibold))
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(question.names.prefix(Self.listedNames).enumerated()), id: \.offset) { _, name in
                    Text(verbatim: name).font(.headline).lineLimit(1)
                }
                if question.names.count > Self.listedNames {
                    Text("… and \(question.names.count - Self.listedNames) more")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            PlannedTourKindPicker(kind: $kind)
            Text("Car and motorcycle tours are listed under Vehicles. You can change the type later.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            HStack {
                Button("Cancel", role: .cancel, action: onCancel)
                    .keyboardShortcut(.cancelAction)
                Spacer()
                Button("Import") { onChoose(kind) }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding(20)
    }
}
