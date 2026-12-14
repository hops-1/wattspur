import MapKit
import SwiftData
import SwiftUI
import WattspurKit
import WattspurMap

/// One planned tour (B-385, design B-371 “Mac”): the map with the line on top, below it the name
/// with the figures, the elevation profile and the actions rename, share GPX and trash.
///
/// Line and profile are coloured by slope (B-394) or blue; the pointer on one shows the spot on
/// the other, and a click holds it (B-392). The map has the styles of the ride maps (B-393).
struct PlannedTourDetailView: View {
    let route: PlannedRoute

    @Environment(RideLibrary.self) private var sharedLibrary
    @Environment(\.undoManager) private var undoManager
    @Environment(\.colorScheme) private var scheme
    private var library: RideLibrary { sharedLibrary.using(undoManager) }

    /// Read once per tour in `.task`, not in `body` (rule 16).
    @State private var loaded: Loaded?
    /// The spot shared by the profile and the map.
    @State private var cursor = TourCursor()
    @State private var renaming = false
    @State private var newName = ""
    /// The rides that followed the tour, and the one whose comparison is open (B-409).
    @State private var rides: [RideOfTour] = []
    /// Opens a ride of this tour in the list of rides (B-411).
    var onOpenRide: (UUID) -> Void = { _ in }
    /// Apple's map or an OpenStreetMap style, the same choice as for rides.
    @AppStorage(SettingsKey.mapType) private var mapType: RideMapType = .standard
    @AppStorage(SettingsKey.tourColourBySlope) private var colourBySlope = true

    private struct Loaded: Sendable {
        let id: UUID
        let coordinates: [CLLocationCoordinate2D]
        let track: PlannedTourTrack
        let stretches: [RouteSlope.Stretch]
        let pieces: [PlannedTourTrack.ProfilePiece]
        let hasSlope: Bool
        /// Curves per kilometre; `nil` for a tour of less than a kilometre (B-419).
        let curvaturePerKm: Double?

        nonisolated init(id: UUID, points: [PlannedTour.Point]) {
            self.id = id
            coordinates = points.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
            track = PlannedTourTrack(points: points)
            stretches = track.stretches
            pieces = track.profilePieces()
            hasSlope = stretches.contains { $0.band != nil }
            curvaturePerKm = TourCurviness.perKm(of: points)
        }
    }

    /// The loaded values, once they belong to the tour shown.
    private var current: Loaded? { loaded?.id == route.id ? loaded : nil }
    private var coloured: Bool { colourBySlope && current?.hasSlope == true }

    var body: some View {
        VStack(spacing: 0) {
            map
                .frame(maxWidth: .infinity)
                .frame(minHeight: 260, maxHeight: .infinity)
            info
        }
        // Esc lets go of a held spot, and only then; without one it is left to the rest of the window.
        .background {
            Button("Release position") { cursor.release() }
                .keyboardShortcut(.cancelAction)
                .disabled(!cursor.isHeld)
                .opacity(0)
                .accessibilityHidden(true)
        }
        // Off the main thread, so a long tour does not stall the arrow keys in the table.
        .task(id: route.id) { await load() }
        .alert("Rename Tour", isPresented: $renaming) {
            TextField("Name", text: $newName)
            Button("Rename") { library.rename(route, to: newName) }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: - Map

    @ViewBuilder
    private var map: some View {
        if let current, !current.coordinates.isEmpty {
            RideMapRepresentable(coordinates: current.coordinates, newStretches: [],
                                 colouring: coloured ? .slope(current.stretches) : .plain,
                                 curvyRoads: nil, ticks: [], mapType: mapType,
                                 isLoop: RideMarker.isLoop(current.coordinates), dark: scheme == .dark,
                                 cursor: cursor, accent: PlannedTourColor.line(scheme))
                // A new tour starts with its whole line in view.
                .id(current.id)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("Map of the planned tour"))
                .mapCredits(for: mapType, curvyRoads: false)
                .overlay(alignment: .topTrailing) {
                    MapCustomizeButton(mapType: $mapType, showsLayers: false)
                        .padding(12)
                }
                .overlay(alignment: .topLeading) {
                    if current.hasSlope {
                        slopeButton
                            .padding(.horizontal, 12)
                            .padding(.top, RideMapView.topBelowScale)
                    }
                }
                .overlay(alignment: .bottomLeading) {
                    if coloured {
                        SlopeMapLegend()
                            .padding(.leading, 12)
                            .padding(.bottom, 40)
                    }
                }
        } else {
            Rectangle().fill(.quaternary)
        }
    }

    private var slopeButton: some View {
        Button {
            colourBySlope.toggle()
        } label: {
            Image(systemName: "chart.line.uptrend.xyaxis")
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .tint(colourBySlope ? Color.track : nil)
        .help(Text("Color the route by slope"))
        .accessibilityLabel(Text("Color the route by slope"))
        .accessibilityValue(Text(colourBySlope ? LocalizedStringKey("On") : LocalizedStringKey("Off")))
        .accessibilityAddTraits(.isToggle)
    }

    // MARK: - Name, figures, profile, actions

    private var info: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: route.name)
                        .font(.title2.bold())
                        .lineLimit(2)
                        .textSelection(.enabled)
                    Text(verbatim: PlannedTourText.figures(of: route))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                    if let perKm = current?.curvaturePerKm {
                        Text("Curviness: \(Curviness.text(perKm: perKm))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                            .help("Counts the tight and the gentle curves along the planned line per kilometre. Straight below 190, curvy from 190, very curvy from 270.")
                    }
                }
                Spacer(minLength: 8)
                actions
            }
            profile
            followedBy
            Text("Navigation comes with a later version, on the iPhone.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    /// The rides that followed this tour; each opens in the list of rides, where the comparison lies on its map (B-409, B-411).
    @ViewBuilder
    private var followedBy: some View {
        if !rides.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text("Planned vs. Ridden")
                    .font(.subheadline.weight(.semibold))
                ForEach(rides) { ride in
                    Button {
                        onOpenRide(ride.id)
                    } label: {
                        HStack(spacing: 8) {
                            Text(verbatim: ride.name)
                            Text(ride.date.formatted(date: .abbreviated, time: .omitted))
                                .foregroundStyle(.secondary)
                            Spacer(minLength: 8)
                            Text(verbatim: RideFormat.distance(ride.distance))
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(10)
            .background(.quinary, in: RoundedRectangle(cornerRadius: 8))
        }
    }

    private var actions: some View {
        HStack(spacing: 8) {
            Button {
                newName = route.name
                renaming = true
            } label: {
                Label("Rename…", systemImage: "pencil")
            }
            Menu {
                PlannedTourKindMenu(route: route) { library.setKind($0, of: route) }
                    .pickerStyle(.inline)
            } label: {
                Label("Change Type", systemImage: PlannedTourKind.symbol(route.kind))
            }
            .menuIndicator(.hidden)
            .fixedSize()
            if let file = PlannedTourFile(route: route) {
                ShareLink(item: file, preview: SharePreview(file.fileName)) {
                    Label("Share GPX", systemImage: "square.and.arrow.up")
                }
            }
            Button(role: .destructive) {
                library.moveToTrash([route])
            } label: {
                Label("Move to Trash", systemImage: "trash")
            }
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.bordered)
        .help(Text("Rename, change the type, share or move the tour to the trash"))
    }

    @ViewBuilder
    private var profile: some View {
        Group {
            if let current, !current.pieces.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    spotLine
                    TourElevationChart(pieces: current.pieces, length: current.track.length,
                                       coloursBySlope: coloured, line: PlannedTourColor.line(scheme),
                                       spot: cursor.current, dashed: !cursor.isHeld)
                        .chartOverlay { proxy in
                            GeometryReader { geometry in
                                let plot = proxy.plotFrame.map { geometry[$0] } ?? .zero
                                Rectangle()
                                    .fill(.clear)
                                    .contentShape(Rectangle())
                                    .onContinuousHover { phase in
                                        switch phase {
                                        case .active(let location):
                                            if let km: Double = proxy.value(atX: location.x - plot.minX) {
                                                cursor.hover(atKm: km)
                                            }
                                        case .ended:
                                            cursor.endHover()
                                        }
                                    }
                                    .onTapGesture { cursor.toggleHold() }
                                    .accessibilityHidden(true)
                            }
                        }
                        .frame(height: 120)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Text("Elevation profile"))
                        .accessibilityValue(Text(verbatim: cursor.current.map(TourSpotText.line) ?? ""))
                }
            } else {
                Text("This tour has no elevation data.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 60)
            }
        }
        .padding(10)
        .background(.quinary, in: RoundedRectangle(cornerRadius: 8))
    }

    /// Above the profile: distance, elevation and slope at the spot, else how to get there.
    private var spotLine: some View {
        HStack(spacing: 8) {
            if let spot = cursor.current {
                Text(verbatim: TourSpotText.line(spot))
                    .monospacedDigit()
                if cursor.isHeld {
                    Image(systemName: "pin.fill")
                        .foregroundStyle(.secondary)
                        .accessibilityLabel(Text("Position held"))
                }
            } else {
                Text("Point at the profile or the route; a click holds the spot.")
                    .foregroundStyle(.secondary)
            }
        }
        .font(.callout)
        .lineLimit(1)
    }

    // MARK: - Loading

    private func load() async {
        let id = route.id
        let points = route.points
        let values = await Task.detached(priority: .userInitiated) { Loaded(id: id, points: points) }.value
        guard !Task.isCancelled else { return }
        cursor.reset(track: values.track)
        loaded = values
        rides = library.rides(following: id)
    }
}
