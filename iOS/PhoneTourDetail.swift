import Charts
import MapKit
import SwiftUI
import WattspurCore
import WattspurKit
import WattspurMap

/// A planned tour (B-373, detail C of B-371): the map with the elevation profile over its lower
/// edge, below it a grouped list with the figures, “Navigate” (B-375), “Planned vs.
/// Ridden” (empty until part 3) and the actions: share the GPX, rename, move to the trash.
///
/// Line and profile are coloured by slope (B-394) or blue; a finger on the profile or a tap on the
/// line shows the spot on both (B-392).
///
/// The line and the profile are loaded once in `.task`, never in the body (rule 16).
struct PlannedTourDetailView: View {
    @Environment(PhoneLibrary.self) private var library
    @Environment(Recorder.self) private var recorder
    @Environment(TourRoads.self) private var roads
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isLandscape) private var isLandscape
    @Environment(\.isPadLayout) private var isPadLayout
    @Environment(\.colorScheme) private var scheme
    /// The tour as it was opened; `tour` follows a new name from here or another device.
    private let opened: PlannedTourSummary
    /// Beside the list (landscape, iPad): the name as a heading instead of the title.
    private let embedded: Bool
    @State private var detail: PhoneDatabase.PlannedTourDetail?
    @State private var line: Line?
    /// The rides that followed the tour, and the one opened from the list (B-409, B-411).
    @State private var rides: [RideOfTour] = []
    @State private var openedRide: RideExchange.Ride?
    /// The spot under the finger on the profile, in kilometres; gone when the finger lifts.
    @State private var chartKm: Double?
    /// Curves per kilometre (B-419), worked out off the main thread once per tour.
    @State private var curvaturePerKm: Double?
    /// The spot tapped on the map, in metres; it stays until the next tap.
    @State private var tappedDistance: Double?
    @AppStorage(PhoneSettingsKey.tourColourBySlope) private var colourBySlope = true
    @State private var renaming = false
    @State private var confirmingDelete = false
    /// The question whether to load the ways before navigating (B-417).
    @State private var askingForWays = false
    /// Apple's map or an OpenStreetMap style, the same choice as for rides (B-226).
    @AppStorage(PhoneSettingsKey.mapType) private var mapType: RideMapType = .standard

    init(tour: PlannedTourSummary, embedded: Bool = false) {
        opened = tour
        self.embedded = embedded
    }

    private var tour: PlannedTourSummary {
        library.plannedTours.first { $0.id == opened.id } ?? opened
    }

    /// The values map and profile are drawn from, worked out once per tour.
    private struct Line {
        let track: PlannedTourTrack
        let stretches: [RouteSlope.Stretch]
        let pieces: [PlannedTourTrack.ProfilePiece]
        let hasSlope: Bool

        init(points: [PlannedTour.Point]) {
            track = PlannedTourTrack(points: points)
            stretches = track.stretches
            pieces = track.profilePieces()
            hasSlope = stretches.contains { $0.band != nil }
        }
    }

    private var coloured: Bool { colourBySlope && line?.hasSlope == true }

    /// The spot shown on map and profile: under the finger on the profile, else the tapped one.
    private var spot: PlannedTourTrack.Spot? {
        guard let metres = chartKm.map({ $0 * 1000 }) ?? tappedDistance else { return nil }
        return line?.track.spot(atDistance: metres)
    }

    var body: some View {
        Group {
            if isLandscape && !embedded {
                landscape
            } else {
                list(mapHeight: embedded ? (isPadLayout ? 440 : 220) : 400)
            }
        }
        .modifier(TourDetailTitle(title: embedded ? nil : tour.name))
        .hidesTabBarInLandscape()
        .toolbar {
            if !embedded {
                ShareLink(item: library.sharedGPX(for: tour), preview: SharePreview(tour.name)) {
                    Label("Share GPX", systemImage: "square.and.arrow.up")
                }
            }
        }
        .sheet(isPresented: $renaming) {
            RenameTourSheet(tour: tour)
        }
        .confirmationDialog("Move this tour to the trash?", isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Move to Trash", role: .destructive) {
                library.moveToTrash(tour)
                if !embedded { dismiss() }
            }
        } message: {
            DeviceText.text("You can restore it in More › Trash for 30 days.", pad: "You can restore it in the trash for 30 days.")
        }
        // Once per tour; a tour from another device comes with its id, so the line follows.
        .task(id: tour.id) {
            detail = library.plannedTourDetail(tour.id)
            line = detail.map { Line(points: $0.points) }
            chartKm = nil
            tappedDistance = nil
            rides = library.rides(followingTour: tour.id)
            curvaturePerKm = nil
            let points = detail?.points ?? []
            let perKm = await Task.detached(priority: .userInitiated) { TourCurviness.perKm(of: points) }.value
            if !Task.isCancelled { curvaturePerKm = perKm }
        }
        .sheet(item: $openedRide) { ride in
            NavigationStack {
                TourDetailView(ride: ride)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) { OpenedRideDone() }
                    }
            }
        }
        .onChange(of: chartKm) {
            if chartKm != nil { tappedDistance = nil }
        }
    }

    // MARK: - Layouts

    /// Landscape on the iPhone, pushed from the list: the map on the left, the list on the right.
    private var landscape: some View {
        HStack(spacing: 12) {
            mapWithProfile(chartHeight: PlannedTourProfile.lowHeight)
                .clipShape(.rect(cornerRadius: 24))
                .containerRelativeFrame(.horizontal) { width, _ in width * 0.5 }
                .padding(.top, 8)
                // The tab bar sits at the bottom left in landscape (B-243); the profile stays above it.
                .padding(.bottom, LandscapeTabBar.height + 8)
            sections(withMap: nil)
        }
        .padding(.leading)
    }

    private func list(mapHeight: CGFloat) -> some View {
        sections(withMap: mapHeight)
    }

    private func sections(withMap mapHeight: CGFloat?) -> some View {
        List {
            if embedded {
                Section {
                    Text(tour.name)
                        .font(.title3.weight(.bold))
                        .accessibilityAddTraits(.isHeader)
                        .listRowInsets(EdgeInsets(top: 4, leading: 4, bottom: 4, trailing: 4))
                        .listRowBackground(Color.clear)
                }
            }
            if let mapHeight {
                Section {
                    mapWithProfile(chartHeight: mapHeight < 300 ? PlannedTourProfile.lowHeight : PlannedTourProfile.height)
                        .frame(height: mapHeight)
                        .clipShape(.rect(cornerRadius: 24))
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
            }
            navigateSection
            // The rules of the way back are a bicycle's (B-417).
            if RecordingAvailability.isSupported, tour.kind.sport == .cycling, let points = detail?.points, points.count > 1 {
                TourRoadsSection(tour: tour.id, points: points)
            }
            figuresSection
            plannedVersusRidden
            actionsSection
        }
        .listStyle(.insetGrouped)
        .listSectionSpacing(.compact)
        // Beside the list in landscape the last rows scroll above the tab bar.
        .tabBarRoomInLandscape()
        .contentMargins(.top, 8, for: .scrollContent)
    }

    // MARK: - Map and profile

    private var coordinates: [CLLocationCoordinate2D] {
        (detail?.points ?? tour.preview).map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
    }

    /// The map with the line and, over its lower edge, the elevation profile.
    private func mapWithProfile(chartHeight: CGFloat) -> some View {
        let coordinates = coordinates
        let spot = spot
        return PhoneMapView(mapType: mapType, segments: [coordinates],
                            colouring: coloured ? .slope(line?.stretches ?? []) : .plain,
                            marker: spot.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) },
                            interactive: true, area: RouteMap.rect(for: coordinates), accent: PlannedTourColor.line(scheme),
                            bottomInset: hasProfile ? chartHeight + PlannedTourProfile.frameHeight + 16 : 0,
                            neutralMarker: true,
                            onTap: { coordinate, reach in
                                let found = line?.track.spot(nearestToLatitude: coordinate.latitude, longitude: coordinate.longitude)
                                tappedDistance = found.flatMap { $0.metres <= reach ? $0.spot.distance : nil }
                            })
            .overlay(alignment: .topTrailing) {
                MapTypeMenu(mapType: $mapType)
                    .padding(8)
            }
            .overlay(alignment: .topLeading) {
                if line?.hasSlope == true {
                    slopeButton
                        .padding(8)
                }
            }
            .overlay(alignment: .bottom) {
                if let line, hasProfile {
                    PlannedTourProfile(pieces: line.pieces, length: line.track.length, coloursBySlope: coloured,
                                       altitudes: detail?.altitudes, spot: spot, chartHeight: chartHeight,
                                       selectedKm: $chartKm)
                        .padding(8)
                        // Above the credit of an OpenStreetMap style.
                        .padding(.bottom, mapType.tileSource == nil ? 0 : 22)
                }
            }
    }

    private var hasProfile: Bool { line?.pieces.isEmpty == false }

    private var slopeButton: some View {
        Button {
            colourBySlope.toggle()
        } label: {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .frame(width: 36, height: 36)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .tint(colourBySlope ? PlannedTourColor.line(scheme) : Color.secondary)
        .accessibilityLabel(Text("Color the route by slope"))
        .accessibilityValue(Text(colourBySlope ? LocalizedStringKey("On") : LocalizedStringKey("Off")))
        .accessibilityAddTraits(.isToggle)
    }

    // MARK: - Sections

    /// Starts the recording along the tour (B-375) with a device of its kind; not on the iPad, which
    /// records no rides.
    private var navigateSection: some View {
        let possible = RecordingAvailability.isSupported && (detail?.points.count ?? 0) > 1
        return Section {
            Button {
                if lacksWays { askingForWays = true } else { navigate() }
            } label: {
                Label("Navigate", systemImage: "location.north.line.fill")
                    .frame(maxWidth: .infinity)
                    .font(.headline)
                    .foregroundStyle(possible ? AnyShapeStyle(.white) : AnyShapeStyle(.secondary))
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(PlannedTourColor.banner(scheme))
            .disabled(!possible)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .alert("Load the ways for this tour?", isPresented: $askingForWays) {
                Button("Load Ways") {
                    navigate()
                    if let points = detail?.points { roads.load(tour.id, points: points) }
                }
                Button("Start Without") { navigate() }
                Button("Cancel", role: .cancel) {}
            } message: {
                if let points = detail?.points {
                    Text("Then Wattspur can show a way back when you leave the tour. About \(RoadArea(tour: points).typicalBytes.formatted(.byteCount(style: .file))). \(RoadDownload.credit)")
                }
            }
        } footer: {
            if RecordingAvailability.isSupported {
                Text("Starts the recording and guides you along the tour.")
            } else {
                Text("You navigate on the iPhone.")
            }
        }
    }

    private func navigate() {
        guard let points = detail?.points else { return }
        recorder.start(device: library.navigationDevice(for: tour.kind),
                       tour: RecordedTour(id: tour.id, name: tour.name, points: points))
    }

    /// Whether the question comes before navigating: a bicycle tour whose ways could be loaded now
    /// and are not there; never without a network.
    private var lacksWays: Bool {
        guard tour.kind.sport == .cycling, roads.isOnline, let points = detail?.points,
              roads.downloads[tour.id] == nil, roads.info(for: tour.id, points: points) == nil else { return false }
        return !RoadArea(tour: points).isTooLarge
    }

    private var figuresSection: some View {
        Section("Tour") {
            LabeledContent("Distance", value: RideFormat.distance(tour.distance))
            if let ascent = tour.ascent {
                LabeledContent("Ascent", value: RideFormat.ascent(ascent))
            }
            if let descent = tour.descent {
                LabeledContent("Descent", value: RideFormat.ascent(descent))
            }
            if let altitudes = detail?.altitudes {
                LabeledContent("Altitude", value: "\(RideFormat.altitude(altitudes.lowerBound)) – \(RideFormat.altitude(altitudes.upperBound))")
            }
            if let curvaturePerKm {
                LabeledContent("Curviness", value: Curviness.text(perKm: curvaturePerKm))
            }
            LabeledContent("Type", value: PlannedTourKind.name(tour.kind))
            LabeledContent("Shape", value: PlannedTourFormat.shape(tour))
            LabeledContent("Source", value: PlannedTourFormat.source(tour.source))
            LabeledContent("Imported", value: tour.createdAt.formatted(date: .long, time: .omitted))
        }
        .monospacedDigit()
    }

    /// The rides that followed this tour; each opens the comparison with the plan (B-409).
    private var plannedVersusRidden: some View {
        Section("Planned vs. Ridden") {
            if rides.isEmpty {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("No ride of this tour yet")
                        Text("Navigate this tour, then Wattspur shows here how the ride went against the plan.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                } icon: {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                        .foregroundStyle(.secondary)
                }
            } else {
                ForEach(rides) { ride in
                    Button {
                        openedRide = library.state?.rides.first { $0.id == ride.id }
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(verbatim: ride.name)
                                Text(ride.date.formatted(date: .abbreviated, time: .omitted))
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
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
        }
    }

    private var actionsSection: some View {
        Section {
            ShareLink(item: library.sharedGPX(for: tour), preview: SharePreview(tour.name)) {
                Label("Share GPX", systemImage: "square.and.arrow.up")
            }
            Button("Rename …", systemImage: "pencil") { renaming = true }
            PlannedTourKindMenu(tour: tour)
            Button("Move to Trash", systemImage: "trash", role: .destructive) { confirmingDelete = true }
        }
    }
}

/// The tour's name as the inline title, except beside the list.
private struct TourDetailTitle: ViewModifier {
    var title: String?

    func body(content: Content) -> some View {
        if let title {
            content
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
        } else {
            content
        }
    }
}

/// The heights over the distance, small and on glass over the map; above them the spot under the
/// finger, else what the slope colours mean.
struct PlannedTourProfile: View {
    var pieces: [PlannedTourTrack.ProfilePiece]
    /// Metres along the tour.
    var length: Double
    var coloursBySlope: Bool
    var altitudes: ClosedRange<Double>?
    var spot: PlannedTourTrack.Spot?
    var chartHeight: CGFloat = height
    @Binding var selectedKm: Double?
    @Environment(\.colorScheme) private var scheme

    /// The chart's height, and the lower one where the map is low (landscape).
    static let height: CGFloat = 96
    static let lowHeight: CGFloat = 64
    /// What the card adds around the chart: the line above it and the padding.
    static let frameHeight: CGFloat = 44

    var body: some View {
        let low = altitudes?.lowerBound ?? 0
        let high = altitudes?.upperBound ?? 0
        VStack(spacing: 4) {
            Group {
                if let spot {
                    Text(verbatim: TourSpotText.line(spot))
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                } else if coloursBySlope {
                    SlopeLegend()
                } else {
                    Text("Elevation profile")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(minHeight: 24)
            TourElevationChart(pieces: pieces, length: length, coloursBySlope: coloursBySlope,
                               line: PlannedTourColor.line(scheme), spot: spot)
                .chartXSelection(value: $selectedKm)
                .frame(height: chartHeight)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("Elevation profile from \(RideFormat.altitude(low)) to \(RideFormat.altitude(high))"))
                .accessibilityValue(Text(verbatim: spot.map(TourSpotText.line) ?? ""))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .glassEffect(.regular, in: .rect(cornerRadius: 16))
    }
}

/// “Done” in the sheet of a ride opened from the page of its tour (B-411).
private struct OpenedRideDone: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button("Done") { dismiss() }
    }
}
