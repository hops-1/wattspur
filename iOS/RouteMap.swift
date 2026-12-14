import MapKit
import SwiftUI
import WattspurCore
import WattspurMap

/// The track of a ride on the map, one line per recording, in the chosen map style (B-226).
/// Without `interactive` it is a picture: no panning or zooming, and every tap goes to the tile around it.
struct RouteMap: View {
    var route: RideExchange.Route
    var interactive = false
    /// The spot under the finger on the chart (B-221), as a dot on the track.
    var marker: CLLocationCoordinate2D?
    /// The track by lean angle (B-246); drawn instead of the plain line when there is one.
    var leanStretches: [RideMotion.LeanStretch] = []
    /// The track by road surface (B-248); the detail map switches between the two.
    var surfaceStretches: [RideMotion.SurfaceStretch] = []
    /// What `leanStretches` stand for: lean angle, or a car's lateral acceleration (B-287).
    var side: SideMeasure = .leanAngle
    /// The track by slope (B-396) from the ride's time series; without it from the route.
    var slopeStretches: [RouteSlope.Stretch] = []
    /// The planned tour the ride followed and the stretches where it left it (B-411); empty without a tour.
    var tour: [PlannedTour.Point] = []
    var deviations: [[RoutePoint]] = []
    /// Whether the menu offers "new paths" (B-422), and what they are once worked out.
    var offersNewPaths = false
    var newPaths: NewPaths.Result?
    /// Which colouring the detail map shows, remembered.
    @AppStorage(PhoneSettingsKey.trackColouring) private var colouring: TrackColouring = .lean
    /// The track by height (B-283), worked out from the route once per route; every ride with heights has it.
    @State private var elevation: RouteElevation.Result?
    /// The track by slope worked out from the route, once per route.
    @State private var routeSlope: [RouteSlope.Stretch] = []
    /// Apple's map or an OpenStreetMap style (B-226), the same for every map; remembered.
    @AppStorage(PhoneSettingsKey.mapType) private var mapType: RideMapType = .standard
    /// The legend shows only its colours; tapped on the detail's map, remembered.
    @AppStorage(PhoneSettingsKey.mapLegendFolded) private var legendFolded = false

    /// The colourings this ride has.
    private var available: [TrackColouring] {
        (leanStretches.isEmpty ? [] : [.lean]) + (surfaceStretches.isEmpty ? [] : [.surface])
            + (elevation == nil ? [] : [.elevation])
            + (slope.contains { $0.band != nil } ? [.slope] : [])
            + (offersNewPaths ? [.newPaths] : [])
    }

    private var slope: [RouteSlope.Stretch] { slopeStretches.isEmpty ? routeSlope : slopeStretches }

    /// The colouring shown: the chosen one if the ride has it, else lean angle or surface. Height, slope
    /// and new paths only when chosen, so a ride without motion keeps its plain line unless asked (B-283).
    private var shown: TrackColouring? {
        if colouring == .plain { return nil }
        if available.contains(colouring) { return colouring }
        return available.first { $0 != .elevation && $0 != .slope && $0 != .newPaths }
    }

    /// The colouring for the map's overlay.
    private var routeColouring: RouteColouring {
        switch shown {
        case .lean: .lean(leanStretches)
        case .surface: .surface(surfaceStretches)
        case .elevation: .elevation(elevation?.stretches ?? [])
        case .slope: .slope(slope)
        // The plain line with the new stretches on top, as on the Mac.
        case .newPaths, nil, .plain?: .plain
        }
    }

    var body: some View {
        PhoneMapView(mapType: mapType, segments: segments, colouring: routeColouring,
                     newStretches: shown == .newPaths ? newPaths?.stretches ?? [] : [], marker: marker,
                     interactive: interactive, area: Self.rect(for: (segments + [tourLine]).flatMap { $0 }),
                     tour: tourLine, deviations: deviations.map(coordinates))
        .allowsHitTesting(interactive)
        // MapKit's "Legal" link still takes taps despite allowsHitTesting(false) and opens
        // Safari; a clear layer on top catches them, so they reach the tile (the attribution
        // stays visible, and the detail's map keeps the working link).
        .overlay {
            if !interactive {
                Color.clear.contentShape(.rect)
            }
        }
        .overlay(alignment: .bottomLeading) {
            // Small at the bottom left, above the credit of an OpenStreetMap style, so it covers
            // little of the ride; on the detail's map a tap folds it to its colours.
            legendView
                .padding(.leading, 8)
                .padding(.bottom, 6 + (mapType.tileSource == nil ? 0 : (interactive ? 34 : 22)))
        }
        .overlay(alignment: .topTrailing) {
            // The map style on the detail map (B-226); the same choice as under More.
            if interactive {
                MapTypeMenu(mapType: $mapType)
                    .padding(8)
            }
        }
        .overlay(alignment: .topLeading) {
            // The colourings the ride has (B-248, B-283), as one button with a menu: four segments
            // were too wide for a small iPhone and covered the style button.
            if interactive {
                if !available.isEmpty {
                    TrackColouringMenu(options: available + [.plain], side: side,
                                       selection: Binding(get: { shown ?? .plain }, set: { colouring = $0 }))
                        .padding(8)
                }
            }
        }
        .task(id: route.identity) {
            elevation = RouteElevation.stretches(route)
            let steepness = RideSlope(route: route)
            routeSlope = steepness.hasSlope ? steepness.stretches : []
        }
        .accessibilityHidden(!interactive)
    }

    /// Without a title (the button above names the colouring), folded to the colours on request.
    @ViewBuilder private var legend: some View {
        let style: LegendStyle = interactive && legendFolded ? .folded : .compact
        switch shown {
        case .lean: LeanLegend(style: style, side: side)
        case .surface: SurfaceLegend(style: style)
        case .elevation: elevation.map { ElevationLegend(scale: $0.scale, style: style) }
        case .slope: RideSlopeLegend(style: style)
        case .newPaths: NewPathsLegend(share: newPaths?.share, style: style)
        case nil, .plain?: EmptyView()
        }
    }

    @ViewBuilder private var legendView: some View {
        if interactive, shown != nil, shown != .plain {
            Button {
                withAnimation(.snappy) { legendFolded.toggle() }
            } label: {
                legend
            }
            .buttonStyle(.plain)
            .accessibilityHint(Text(legendFolded ? "Shows the values of the colours" : "Shows only the colours"))
        } else {
            legend
        }
    }

    private var tourLine: [CLLocationCoordinate2D] {
        tour.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
    }

    private func coordinates(_ points: [RoutePoint]) -> [CLLocationCoordinate2D] {
        points.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
    }

    private var segments: [[CLLocationCoordinate2D]] {
        route.segments.map { segment in
            zip(segment.latitude, segment.longitude).map { CLLocationCoordinate2D(latitude: $0, longitude: $1) }
        }
    }

    /// The track's bounding box with a margin, so the line does not touch the edges.
    static func rect(for coordinates: [CLLocationCoordinate2D]) -> MKMapRect {
        let points = coordinates.map(MKMapPoint.init)
        guard let first = points.first else { return .world }
        var rect = MKMapRect(origin: first, size: MKMapSize(width: 0, height: 0))
        for point in points.dropFirst() {
            rect = rect.union(MKMapRect(origin: point, size: MKMapSize(width: 0, height: 0)))
        }
        let margin = max(rect.width, rect.height) * 0.15 + 200
        return rect.insetBy(dx: -margin, dy: -margin)
    }
}

/// Chooses the map style (B-226): Apple's three and the OpenStreetMap styles, as on the Mac. `extra`
/// adds choices above the styles, e.g. lines or heat map on the map of all rides.
struct MapTypeMenu<Extra: View>: View {
    @Binding var mapType: RideMapType
    var size: CGFloat = 36
    @ViewBuilder var extra: Extra

    var body: some View {
        Menu {
            extra
            Picker("Map Style", selection: $mapType) {
                Section("Apple") {
                    ForEach(RideMapType.apple) { Text($0.label).tag($0) }
                }
                Section("OpenStreetMap") {
                    ForEach(RideMapType.openStreetMapStyles) { Text($0.label).tag($0) }
                }
            }
        } label: {
            Image(systemName: "square.3.layers.3d")
                .font(size > 40 ? .title3 : .body)
                .frame(width: size, height: size)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .tint(Color.track)
        .accessibilityLabel(Text("Map Style"))
    }
}

extension MapTypeMenu where Extra == EmptyView {
    init(mapType: Binding<RideMapType>, size: CGFloat = 36) {
        self.init(mapType: mapType, size: size) { EmptyView() }
    }
}

/// The colouring of the track on the detail map (B-248, B-283): a button in the track colour with the
/// chosen one, the others in its menu. Fits a small iPhone, also in landscape.
struct TrackColouringMenu: View {
    let options: [TrackColouring]
    var side: SideMeasure = .leanAngle
    @Binding var selection: TrackColouring

    var body: some View {
        Menu {
            Picker("Track Colour", selection: $selection) {
                ForEach(options, id: \.self) { option in
                    Label(option.name(side: side), systemImage: option.symbol).tag(option)
                }
            }
        } label: {
            Label(selection.name(side: side), systemImage: selection.symbol)
                .font(.subheadline.weight(.medium))
                .lineLimit(1)
                .padding(.horizontal, 12)
                .frame(height: 36)
        }
        .buttonStyle(.glass)
        .tint(Color.track)
        .accessibilityLabel(Text("Track Colour"))
        .accessibilityValue(Text(selection.name(side: side)))
    }
}

/// What the detail map colours the track by (B-248, B-283). Stored: only add cases.
enum TrackColouring: String {
    case lean, surface, elevation, slope, newPaths
    /// One colour, without a colouring.
    case plain

    var name: LocalizedStringKey {
        switch self {
        case .lean: "Lean Angle"
        case .surface: "Surface"
        case .elevation: "Route Elevation"
        case .slope: "Slope"
        case .newPaths: "New Roads"
        case .plain: "Plain"
        }
    }

    /// For a car the lean colouring is the lateral acceleration (B-287); the stored value stays `lean`.
    func name(side: SideMeasure) -> LocalizedStringKey {
        self == .lean && side == .lateralAcceleration ? "Lateral Acceleration" : name
    }

    var symbol: String {
        switch self {
        case .lean: "angle"
        case .surface: "road.lanes"
        case .elevation: "mountain.2"
        case .slope: "chart.line.uptrend.xyaxis"
        case .newPaths: "sparkles"
        case .plain: "scribble"
        }
    }
}

/// How much a legend of the coloured track shows: with its title (recording), one line of values
/// (the ride's map, whose button names the colouring), or only the colours (folded).
enum LegendStyle { case full, compact, folded }

/// The glass behind a legend, with the title only in `.full`.
private struct LegendFrame<Content: View>: View {
    let title: LocalizedStringKey
    let style: LegendStyle
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if style == .full { Text(title).font(.caption2.weight(.semibold)) }
            content
        }
        .padding(.horizontal, style == .folded ? 6 : 8)
        .padding(.vertical, style == .full ? 6 : 5)
        .glassEffect(.regular, in: .rect(cornerRadius: style == .full ? 10 : 8))
    }
}

/// What the colours of the track by height mean (B-283): blue at the lowest point, red at the highest.
struct ElevationLegend: View {
    let scale: RouteElevation.Scale
    var style = LegendStyle.full

    var body: some View {
        LegendFrame(title: "Route Elevation", style: style) {
            HStack(spacing: 6) {
                if style != .folded { Text(RideFormat.altitude(scale.lowest)).font(.caption2).monospacedDigit() }
                Capsule()
                    .fill(LinearGradient(colors: (0..<RouteElevation.levels).map(Color.elevation), startPoint: .leading, endPoint: .trailing))
                    .frame(width: style == .folded ? 28 : 50, height: 4)
                if style != .folded { Text(RideFormat.altitude(scale.highest)).font(.caption2).monospacedDigit() }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Track coloured by elevation, from blue at \(RideFormat.altitude(scale.lowest)) to red at \(RideFormat.altitude(scale.highest))"))
    }
}

/// What the colours of the track by slope mean (B-396): the six steps, as for a planned tour.
private struct RideSlopeLegend: View {
    var style = LegendStyle.full

    var body: some View {
        LegendFrame(title: "Slope", style: style) {
            SlopeLegend(labels: style != .folded)
        }
    }
}

/// The blue of the stretches no earlier ride had passed (B-422), with their share of the ride once
/// it is worked out.
private struct NewPathsLegend: View {
    var share: Double?
    var style = LegendStyle.full

    var body: some View {
        LegendFrame(title: "New Roads", style: style) {
            HStack(spacing: style == .folded ? 2 : 6) {
                entry(Color.track, "Ridden before")
                entry(Color.map(MapPalette.newPaths), "New")
                if style != .folded {
                    if let share {
                        Text(share, format: .percent.precision(.fractionLength(0)))
                            .font(.caption2.weight(.semibold))
                            .monospacedDigit()
                    } else {
                        ProgressView().controlSize(.mini)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(share.map { Text("Blue: \($0.formatted(.percent.precision(.fractionLength(0)))) of the ride on roads no earlier ride had passed") }
                            ?? Text("Looking for new roads"))
    }

    private func entry(_ color: Color, _ name: LocalizedStringKey) -> some View {
        HStack(spacing: 2) {
            Capsule().fill(color).frame(width: 10, height: 4)
            if style != .folded { Text(name).font(.caption2) }
        }
    }
}

/// What the colours of the track by road surface mean (B-248).
private struct SurfaceLegend: View {
    var style = LegendStyle.full

    var body: some View {
        LegendFrame(title: "Surface", style: style) {
            HStack(spacing: style == .folded ? 2 : 6) {
                ForEach(RideMotion.SurfaceBand.allCases, id: \.self) { band in
                    HStack(spacing: 2) {
                        Capsule().fill(Color.surface(band)).frame(width: 10, height: 4)
                        if style != .folded { Text(band.name).font(.caption2) }
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Track coloured by road surface: grey smooth, yellow uneven, brown rough"))
    }
}

extension RideMotion.SurfaceBand {
    /// "Smooth", "Uneven", "Rough".
    var name: LocalizedStringKey {
        switch self {
        case .smooth: "Smooth"
        case .uneven: "Uneven"
        case .rough: "Rough"
        }
    }
}

/// What the colours of the track by lean angle mean (B-246).
private struct LeanLegend: View {
    var style = LegendStyle.full
    /// A car's lateral acceleration in steps of 0.1 g (B-287).
    var side: SideMeasure = .leanAngle

    var body: some View {
        LegendFrame(title: side == .leanAngle ? "Lean Angle" : "Lateral Acceleration", style: style) {
            HStack(spacing: style == .folded ? 2 : 6) {
                ForEach(RideMotion.LeanBand.allCases, id: \.self) { band in
                    HStack(spacing: 2) {
                        Capsule().fill(Color.lean(band)).frame(width: 10, height: 4)
                        if style != .folded {
                            Text(verbatim: Self.label(band, side: side))
                                .font(.caption2)
                                .monospacedDigit()
                        }
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(side == .leanAngle ? Text("Track coloured by lean angle, from green upright to purple at 40° and more")
                                               : Text("Track coloured by lateral acceleration, from green below 0.1 g to purple at 0.4 g and more"))
    }

    /// The lower end of a band, short: “20°” or “0.2 g”, the top band with a plus.
    static func label(_ band: RideMotion.LeanBand, side: SideMeasure) -> String {
        switch side {
        case .leanAngle:
            return band == .extreme ? "40°+" : "\(Int(band.lowerBound))°"
        case .lateralAcceleration:
            let g = (Double(band.rawValue) / 10).formatted(.number.precision(.fractionLength(1)))
            return band == .extreme ? "\(g) g+" : "\(g) g"
        }
    }
}

/// The map of a ride once its route is loaded; a quiet placeholder until then or without GPS.
struct RideMap: View {
    @Environment(PhoneLibrary.self) private var library
    var ride: RideExchange.Ride
    /// For the sample ride, whose route is not in the store.
    var route: RideExchange.Route?
    var interactive = false
    var marker: CLLocationCoordinate2D?
    var leanStretches: [RideMotion.LeanStretch] = []
    var surfaceStretches: [RideMotion.SurfaceStretch] = []
    var side: SideMeasure = .leanAngle
    var slopeStretches: [RouteSlope.Stretch] = []
    /// The planned tour and the deviations on the map of the ride (B-411).
    var tour: [PlannedTour.Point] = []
    var deviations: [[RoutePoint]] = []
    @State private var loaded: RideExchange.Route?
    @State private var finished = false
    @AppStorage(PhoneSettingsKey.trackColouring) private var colouring: TrackColouring = .lean
    /// "New paths" of the ride (B-422), once chosen.
    @State private var newPaths: NewPaths.Result?

    /// Only the detail's map of a ride of the own store, not the sample ride.
    private var offersNewPaths: Bool { interactive && route == nil && library.database != nil }
    /// Nothing is worked out before "new paths" is chosen.
    private var newPathsKey: String? {
        offersNewPaths && colouring == .newPaths ? "\(ride.id)|\(ride.routeFile ?? "")" : nil
    }

    var body: some View {
        Group {
            if let shown = route ?? loaded, shown.pointCount > 0 {
                RouteMap(route: shown, interactive: interactive, marker: marker, leanStretches: leanStretches,
                         surfaceStretches: surfaceStretches, side: side, slopeStretches: slopeStretches,
                         tour: tour, deviations: deviations, offersNewPaths: offersNewPaths, newPaths: newPaths)
                    // A fresh map for each route: `Map(initialPosition:)` frames the track only once,
                    // so the tile "Last Ride" kept the view of the ride before (B-275), and of the
                    // recording after the Mac brought its Bosch file (B-279).
                    .id(shown.identity)
            } else {
                Rectangle()
                    .fill(.quaternary)
                    .overlay {
                        if finished || ride.routeFile == nil {
                            Label("No GPS track", systemImage: "location.slash")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        } else {
                            ProgressView()
                        }
                    }
            }
        }
        .task(id: newPathsKey) {
            newPaths = nil
            guard newPathsKey != nil else { return }
            newPaths = await library.newPaths(for: ride)
        }
        .task(id: ride.routeFile) {
            guard route == nil else { return }
            // Another ride in the same place (a new last ride): not the old track until the new one is loaded.
            if loaded?.rideID != ride.id { loaded = nil }
            loaded = await library.route(for: ride)
            finished = true
        }
    }
}
