import MapKit
import SwiftData
import SwiftUI
import WattspurKit

extension View {
    /// The sheets, alerts and the notice of the manual import.
    func importFlow(_ flow: ImportFlow) -> some View {
        modifier(ImportFlowModifier(flow: flow))
    }
}

private struct ImportFlowModifier: ViewModifier {
    @Bindable var flow: ImportFlow
    @Environment(\.undoManager) private var undoManager
    @Environment(ImportLog.self) private var importLog
    /// The sport of the sidebar: what the kind of a planned tour starts with (B-398).
    @AppStorage(SettingsKey.shownSport) private var shownSport: Sport = .cycling

    @Environment(RideLibrary.self) private var sharedLibrary
    private var library: RideLibrary { sharedLibrary.using(undoManager) }

    func body(content: Content) -> some View {
        content
            .sheet(item: $flow.bikeQuestion) { question in
                GPXBikeSheet(question: question) { bike in
                    flow.confirm(question, bike: bike, library: library, record: importLog.record)
                }
            }
            // “Ride or planned tour?” (B-372): only the buttons close it; Esc is “Cancel”.
            .sheet(item: Binding(get: { flow.tourQuestion }, set: { _ in })) { question in
                TourChoiceSheet(question: question, suggestedKind: PlannedTourKind.suggestion(for: shownSport)) {
                    TourPreviewMap(points: question.tour.points)
                } onChoose: { asTour, kind in
                    flow.answer(question, asTour: asTour, kind: kind)
                } onCancel: {
                    flow.skip(question)
                }
                .frame(width: 440)
                .interactiveDismissDisabled()
            }
            // “Which type of tour?” (B-398), once for the tours that are not asked anything else.
            .sheet(item: Binding(get: { flow.tourKindQuestion }, set: { _ in })) { question in
                TourKindSheet(question: question, suggestedKind: PlannedTourKind.suggestion(for: shownSport)) { kind in
                    flow.confirm(question, kind: kind)
                } onCancel: {
                    flow.skip(question)
                }
                .frame(width: 400)
                .interactiveDismissDisabled()
            }
            // Only the buttons close it, so a decision is never skipped by accident; Esc is "Skip".
            .sheet(item: Binding(get: { flow.comparisons.first }, set: { _ in })) { comparison in
                DuplicateSheet(comparison: comparison, onSkip: { flow.skip() },
                               onNew: { flow.importAsNew(comparison, library: library, record: importLog.record) },
                               onUpdate: { flow.update(comparison, library: library) })
            }
            .alert(item: $flow.report) { report in
                Alert(title: Text("Import finished"), message: Text(report.message))
            }
            .confirmationDialog(
                Text("Some rides are already in your library"),
                isPresented: Binding(get: { flow.plainDuplicates != nil }, set: { if !$0 { flow.plainDuplicates = nil } }),
                presenting: flow.plainDuplicates
            ) { report in
                Button("Update from New Files") { flow.updatePlainDuplicates(report, library: library) }
                Button("Skip", role: .cancel) { flow.plainDuplicates = nil }
            } message: { report in
                Text(report.duplicateQuestion)
            }
            .overlay(alignment: .bottom) {
                if let attached = flow.attached {
                    AttachedNotice(attached: attached, onShow: flow.onSelect.map { select in
                        { if let id = attached.rideIDs.first { select(id) }; flow.attached = nil }
                    }, onDismiss: { flow.attached = nil })
                    .padding(16)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .task(id: attached) {
                        try? await Task.sleep(for: .seconds(9))
                        flow.attached = nil
                    }
                }
            }
            .animation(.snappy, value: flow.attached)
    }
}

// MARK: - Planned tour

/// The line of a planned tour on a still map, for the question “Ride or planned tour?” (B-372).
private struct TourPreviewMap: View {
    let points: [PlannedTour.Point]
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Map(initialPosition: .automatic, interactionModes: []) {
            MapPolyline(coordinates: points.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) })
                .stroke(PlannedTourColor.line(scheme), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
        }
        .mapStyle(.standard(elevation: .flat, pointsOfInterest: .excludingAll))
    }
}

// MARK: - Notice

/// "GPX attached to …": the file was joined to a Bosch ride without asking (mockup, step "attached").
private struct AttachedNotice: View {
    let attached: ImportFlow.Attached
    let onShow: (() -> Void)?
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(Color.green, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.callout.weight(.semibold))
                Text(subtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer(minLength: 12)
            if let onShow {
                Button("Show", action: onShow)
            }
            Button(action: onDismiss) {
                Image(systemName: "xmark").font(.system(size: 9, weight: .bold))
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .help(Text("Hide"))
            .accessibilityLabel(Text("Hide"))
        }
        .padding(12)
        .frame(maxWidth: 560)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(.separator))
        .shadow(color: .black.opacity(0.15), radius: 12, y: 4)
        .accessibilityElement(children: .combine)
    }

    private var title: String {
        attached.rideIDs.count == 1
            ? String(localized: "GPX attached to “\(attached.rideName)”")
            : String(localized: "\(attached.rideIDs.count) GPX files attached to rides")
    }

    private var subtitle: String {
        attached.sensors
            ? String(localized: "Heart rate and temperature added · Bosch values unchanged")
            : String(localized: "Source noted · Bosch values unchanged")
    }
}
