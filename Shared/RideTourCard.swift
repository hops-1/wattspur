import SwiftUI
import WattspurCore
import WattspurKit

/// What a ride's page knows about its tour (B-411): the comparison of a ride that followed one, or the
/// tour that probably fits a ride without one, and the tours to choose from. Read once per ride and
/// worked out off the main thread (rule 16); the app's map reads `showsOnMap`, `input` and
/// `comparison` to draw the tour and the deviations in the map of the ride.
@MainActor @Observable
final class RideTourModel {
    /// Where the library answers; the apps fill it with their own store.
    struct Source {
        var comparisonInput: (UUID) -> TourComparisonInput?
        var suggestionInput: (UUID) -> TourSuggestionInput?
        var choices: () -> [TourChoice]
        var setTour: (_ tourID: UUID?, _ rideID: UUID) -> Void
    }

    struct Suggestion: Equatable {
        var tourID: UUID
        var name: String
        var onTourShare: Double
    }

    let rideID: UUID
    private let source: Source
    private(set) var input: TourComparisonInput?
    private(set) var comparison: TourComparison?
    private(set) var suggestion: Suggestion?
    private(set) var choices: [TourChoice] = []
    private(set) var finished = false
    /// Whether the tour and the deviations lie on the map of the ride; on while a ride has a tour.
    var showsOnMap = true

    init(rideID: UUID, source: Source) {
        self.rideID = rideID
        self.source = source
    }

    /// The map's extra lines, empty while they are off or the ride has no tour.
    var tourLine: [PlannedTour.Point] { showsOnMap ? input?.tourPoints ?? [] : [] }
    var deviationLines: [[RoutePoint]] { showsOnMap ? comparison?.deviations.map(\.points) ?? [] : [] }

    func reload() async {
        let id = rideID
        input = source.comparisonInput(id)
        comparison = nil
        suggestion = nil
        choices = source.choices()
        if let value = input {
            comparison = await Task.detached(priority: .userInitiated) { value.compare() }.value
        } else if !choices.isEmpty, let value = source.suggestionInput(id) {
            let found = await Task.detached(priority: .userInitiated) { value.suggestion() }.value
            suggestion = found.map { Suggestion(tourID: $0.tourID, name: $0.name, onTourShare: $0.onTourShare) }
        }
        finished = true
    }

    /// Links the ride with a tour, or with none, and reads everything again.
    func choose(_ tourID: UUID?) async {
        source.setTour(tourID, rideID)
        if tourID != nil { showsOnMap = true }
        await reload()
    }
}

/// On the page of a ride (B-411, design “A” of B-402 moved into the map of the ride): for a ride that
/// followed a tour the switch “Show the tour on the map”, the figures of both and one row for each
/// deviation; for a ride without one the tour that fits, or the way to choose one.
struct RideTourCard: View {
    @Bindable var model: RideTourModel
    /// A tap on the row of a deviation: the app shows the place on the map and in the charts.
    var onSelect: ((TourComparison.Deviation) -> Void)?
    @Environment(\.colorScheme) private var scheme
    @State private var choosing = false
    /// Folded to its heading, remembered (B-411).
    @AppStorage("rideTourCardExpanded") private var expanded = true

    private var deviationColour: Color { PlannedTourColor.deviation(scheme) }

    var body: some View {
        Group {
            if let input = model.input {
                linked(input)
            } else if let suggestion = model.suggestion {
                suggested(suggestion)
            } else if model.finished, !model.choices.isEmpty {
                chooseRow
            }
        }
        .sheet(isPresented: $choosing) {
            TourChoiceList(choices: model.choices) { id in
                choosing = false
                Task { await model.choose(id) }
            }
        }
    }

    // MARK: - A ride that followed a tour

    private func linked(_ input: TourComparisonInput) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Button { withAnimation(.snappy) { expanded.toggle() } } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.secondary)
                            .rotationEffect(.degrees(expanded ? 90 : 0))
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Planned vs. Ridden").font(.headline)
                            Text(verbatim: expanded ? String(localized: "Tour “\(input.tourName)”") : foldedLine(input))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityValue(Text(expanded ? "Expanded" : "Collapsed"))
                Spacer(minLength: 8)
                Menu {
                    Button("Choose Another Tour…", systemImage: "arrow.left.arrow.right") { choosing = true }
                    Button("Unlink the Tour", systemImage: "link.badge.plus") {
                        Task { await model.choose(nil) }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle").font(.title3)
                }
                .menuStyle(.button)
                .buttonStyle(.plain)
                .accessibilityLabel(Text("Tour options"))
            }
            if expanded {
                Toggle("Show the tour on the map", isOn: $model.showsOnMap)
                if model.showsOnMap { legendRow }
                if let comparison = model.comparison {
                    figures(input, comparison)
                    rows(comparison)
                } else if model.finished {
                    Text("This ride and tour have no line to compare.")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(14)
        .background(.quinary, in: RoundedRectangle(cornerRadius: 14))
    }

    /// The heading's second line while the card is folded: the share on the tour.
    private func foldedLine(_ input: TourComparisonInput) -> String {
        guard let comparison = model.comparison else { return String(localized: "Tour “\(input.tourName)”") }
        return String(localized: "\(TourComparisonText.share(comparison.onTourShare)) of the ride on the tour")
    }

    private var legendRow: some View {
        HStack(spacing: 14) {
            legend(PlannedTourColor.comparison(scheme), "Planned")
            legend(deviationColour, "Deviation")
        }
        .font(.footnote)
    }

    private func legend(_ colour: Color, _ title: LocalizedStringKey) -> some View {
        HStack(spacing: 5) {
            Capsule().fill(colour).frame(width: 18, height: 5)
            Text(title).foregroundStyle(.secondary)
        }
    }

    private func figures(_ input: TourComparisonInput, _ comparison: TourComparison) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Grid(alignment: .trailing, horizontalSpacing: 14, verticalSpacing: 6) {
                GridRow {
                    Text("").gridColumnAlignment(.leading)
                    Text("Planned").foregroundStyle(.secondary)
                    Text("Ridden").foregroundStyle(.secondary)
                    Text("Difference").foregroundStyle(.secondary)
                }
                .font(.footnote)
                GridRow {
                    Text("Distance").gridColumnAlignment(.leading)
                    Text(verbatim: ValueFormat.distance(input.tourDistance))
                    Text(verbatim: ValueFormat.distance(input.rideDistance))
                    Text(verbatim: TourComparisonText.difference(input.rideDistance - input.tourDistance))
                        .fontWeight(.semibold)
                }
                if let planned = input.tourAscent, let ridden = input.rideAscent {
                    GridRow {
                        Text("Ascent").gridColumnAlignment(.leading)
                        Text(verbatim: TourSpotText.metres(Double(planned)))
                        Text(verbatim: TourSpotText.metres(Double(ridden)))
                        Text(verbatim: TourComparisonText.ascentDifference(ridden - planned))
                            .fontWeight(.semibold)
                    }
                }
            }
            .monospacedDigit()
            Divider()
            Text("\(TourComparisonText.share(comparison.onTourShare)) of the ride on the tour")
                .font(.callout.weight(.semibold))
        }
    }

    @ViewBuilder
    private func rows(_ comparison: TourComparison) -> some View {
        if comparison.followedTour {
            Label("The ride followed the tour.", systemImage: "checkmark.circle")
                .foregroundStyle(.secondary)
        } else {
            VStack(spacing: 8) {
                ForEach(comparison.deviations) { deviation in
                    row(title: TourComparisonText.title(deviation), detail: TourComparisonText.detail(deviation),
                        value: deviation.difference.map(TourComparisonText.difference),
                        select: onSelect.map { action in { action(deviation) } })
                }
                ForEach(comparison.notRidden) { stretch in
                    row(title: TourComparisonText.title(stretch), detail: TourComparisonText.detail(stretch), value: nil)
                }
            }
        }
    }

    @ViewBuilder
    private func row(title: String, detail: String, value: String?, select: (() -> Void)? = nil) -> some View {
        if let select {
            Button(action: select) { rowContent(title: title, detail: detail, value: value, tappable: true) }
                .buttonStyle(.plain)
                .accessibilityHint(Text("Shows the place on the map"))
        } else {
            rowContent(title: title, detail: detail, value: value, tappable: false)
        }
    }

    private func rowContent(title: String, detail: String, value: String?, tappable: Bool) -> some View {
        HStack(spacing: 10) {
            Capsule().fill(deviationColour).frame(width: 4, height: 34)
            VStack(alignment: .leading, spacing: 1) {
                Text(verbatim: title).font(.callout.weight(.semibold))
                Text(verbatim: detail).font(.footnote).foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            if let value { Text(verbatim: value).font(.callout.weight(.semibold)).monospacedDigit() }
            if tappable {
                Image(systemName: "scope").font(.footnote).foregroundStyle(.tertiary).accessibilityHidden(true)
            }
        }
        .padding(10)
        .background(.background.opacity(0.6), in: RoundedRectangle(cornerRadius: 10))
        .contentShape(RoundedRectangle(cornerRadius: 10))
        .accessibilityElement(children: .combine)
    }

    // MARK: - A ride without a tour

    private func suggested(_ suggestion: RideTourModel.Suggestion) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Image(systemName: "point.topleft.down.to.point.bottomright.curvepath")
                    .font(.title3)
                    .foregroundStyle(.tint)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Compare with a tour?").font(.headline)
                    Text("This ride looks like the tour “\(suggestion.name)”.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            HStack(spacing: 10) {
                Button("Compare") { Task { await model.choose(suggestion.tourID) } }
                    .buttonStyle(.borderedProminent)
                Button("Another Tour…") { choosing = true }
                    .buttonStyle(.bordered)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(.quinary, in: RoundedRectangle(cornerRadius: 14))
    }

    private var chooseRow: some View {
        Button { choosing = true } label: {
            HStack(spacing: 12) {
                Image(systemName: "point.topleft.down.to.point.bottomright.curvepath")
                    .font(.title3)
                    .foregroundStyle(.tint)
                Text("Compare with a Tour").font(.headline)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(14)
            .background(.quinary, in: RoundedRectangle(cornerRadius: 14))
            .contentShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}

/// The tours to choose from for the comparison (B-411).
struct TourChoiceList: View {
    let choices: [TourChoice]
    let onChoose: (UUID) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(choices) { choice in
                Button { onChoose(choice.id) } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: choice.name).font(.headline).lineLimit(2)
                        Text(verbatim: figures(choice)).font(.subheadline).foregroundStyle(.secondary).monospacedDigit()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .navigationTitle("Compare with a Tour")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
        .frame(minWidth: 320, minHeight: 360)
    }

    private func figures(_ choice: TourChoice) -> String {
        let distance = ValueFormat.distance(choice.distance)
        guard let ascent = choice.ascent else { return distance }
        return String(localized: "\(distance) · \(ascent) m ascent")
    }
}
