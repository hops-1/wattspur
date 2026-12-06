import CoreLocation
import SwiftData
import SwiftUI
import WattspurKit
import WattspurMap

/// Ride detail: map, key figures, details and charts (TOUR-01 … TOUR-05).
struct RideDetailView: View {
    let rideID: UUID
    /// Called with the original rides after splitting a merged ride (B-095).
    var onSplit: ([UUID]) -> Void = { _ in }
    /// Opens Highlights › Records (ADV-R2).
    var onShowRecords: () -> Void = {}
    /// Lists the rides on this ride's route (B-118).
    var onShowSimilar: () -> Void = {}
    /// Lists the rides of the saved route this ride is on (B-121).
    var onShowRoute: (UUID) -> Void = { _ in }
    @Query private var rides: [Ride]

    init(rideID: UUID, onSplit: @escaping ([UUID]) -> Void = { _ in }, onShowRecords: @escaping () -> Void = {},
         onShowSimilar: @escaping () -> Void = {}, onShowRoute: @escaping (UUID) -> Void = { _ in }) {
        self.rideID = rideID
        self.onSplit = onSplit
        self.onShowRecords = onShowRecords
        self.onShowSimilar = onShowSimilar
        self.onShowRoute = onShowRoute
        _rides = Query(filter: #Predicate<Ride> { $0.id == rideID })
    }

    var body: some View {
        if let ride = rides.first {
            RideDetailContent(ride: ride, onSplit: onSplit, onShowRecords: onShowRecords, onShowSimilar: onShowSimilar,
                              onShowRoute: onShowRoute)
        } else {
            ContentUnavailableView("Select a ride", systemImage: "bicycle")
        }
    }
}

private struct RideDetailContent: View {
    let ride: Ride
    let onSplit: ([UUID]) -> Void
    let onShowRecords: () -> Void
    let onShowSimilar: () -> Void
    let onShowRoute: (UUID) -> Void
    /// All rides that count, to find the records this ride holds (ADV-R2).
    @Query(filter: Ride.listedPredicate)
    private var listedRides: [Ride]

    @AppStorage(SettingsKey.mapType) private var mapType: RideMapType = .standard
    /// "From pedal power" or "with profile" (SET-06, B-067).
    @AppStorage(SettingsKey.calorieMode) private var calorieMode: CalorieMode = .fromWork
    @Query private var riders: [Rider]
    private var calories: CalorieModel { CalorieModel(mode: calorieMode, rider: riders.first) }
    @Environment(NewPathsStore.self) private var newPaths
    @Environment(RouteSimilarityStore.self) private var similarity
    @Environment(RideLibrary.self) private var sharedLibrary
    /// The saved routes (B-121) and where the similarity search of a new filter starts (SET).
    @Query private var routeGroups: [RouteGroup]
    @AppStorage(SettingsKey.similarRoutesThreshold) private var similarDefault = RouteSimilarity.defaultThreshold
    /// Other rides on this ride's route at that similarity; `nil` until the index is there.
    @State private var similarCount: Int?
    /// The tour of this ride and its comparison (B-409, B-411), read once per ride.
    @State private var tourModel: RideTourModel?
    @State private var route: [RoutePoint] = []
    /// The route in pieces by curve (B-181) and whether the map shows them.
    @State private var curves: [CurvatureAnalyzer.Piece] = []
    @AppStorage(SettingsKey.routeByCurves) private var colourByCurves = false
    /// The new stretches against the ones ridden before; on unless switched off (B-413).
    @AppStorage(SettingsKey.routeByNew) private var colourByNew = true
    /// Lean, acceleration and sprint, and the route by lean angle (B-247); only rides recorded with
    /// the iPhone app from 0.5.1 on have them.
    @State private var motion: RideMotion?
    @State private var leanStretches: [RideMotion.LeanStretch] = []
    @AppStorage(SettingsKey.routeByLean) private var colourByLean = true
    /// The route by road surface (B-248).
    @State private var surfaceStretches: [RideMotion.SurfaceStretch] = []
    @AppStorage(SettingsKey.routeBySurface) private var colourBySurface = false
    /// The route by height (B-063).
    @State private var elevation: RouteElevation.Result?
    @AppStorage(SettingsKey.routeByElevation) private var colourByElevation = false
    /// The route and the elevation chart by slope (B-396); `nil` for a ride without heights.
    @State private var slope: RideSlope?
    @State private var slopePieces: [RideSlope.Piece] = []
    @State private var timeSlopePieces: [RideSlope.Piece] = []
    @AppStorage(SettingsKey.routeBySlope) private var colourBySlope = false
    @AppStorage(SettingsKey.showsCurvyRoads) private var showsCurvyRoads = false
    @Environment(CurvyRoadsStore.self) private var curvyRoads
    @State private var points: [ChartPoint] = []
    /// The same series over the time since the start (B-065).
    @State private var timePoints: [ChartPoint] = []
    /// x axis of the charts, remembered (TOUR-07).
    @AppStorage(SettingsKey.chartAxis) private var chartAxis: ChartAxis = .distance
    /// Where the parts of a merged ride meet (B-131).
    @State private var joins: [RideMerge.Join] = []
    /// The spot shared by the charts and the map (B-062).
    @State private var cursor = RideCursor()
    /// On a wide window the map beside name, figures and charts (B-397), and how wide that column is.
    @AppStorage(SettingsKey.rideSideBySide) private var sideBySide = false
    @AppStorage(SettingsKey.rideColumnWidth) private var columnWidth = SideBySide.defaultColumn
    @State private var showDetails = true
    /// The width of the column below the map, to put the comparison beside the charts when it is wide.
    @State private var contentWidth: CGFloat = 0
    @State private var exporting = false

    var body: some View {
        GeometryReader { proxy in
            let range = SideBySide.columnRange(width: proxy.size.width)
            Group {
                if let range, sideBySide {
                    besideLayout(columnRange: range)
                } else {
                    stackedLayout(height: proxy.size.height, canSplit: range != nil)
                }
            }
            .environment(cursor)
        }
        // Esc lets go of a held spot, and only then; without one it is left to the rest of the window.
        .background {
            Button("Release position") { cursor.release() }
                .keyboardShortcut(.cancelAction)
                .disabled(!cursor.isHeld)
                .opacity(0)
                .accessibilityHidden(true)
        }
        // Again when the open ride changes too (Bosch FIT, attached GPX, a change from the iPhone; R-57),
        // and off the main thread, so a long ride does not stall opening or the arrow keys (R-58).
        .task(id: DetailKey(ride)) {
            let data = ride.samplesData
            let kind = ride.deviceKind
            let computed = await Task.detached(priority: .userInitiated) { DetailValues(samplesData: data, kind: kind) }.value
            guard !Task.isCancelled else { return }
            route = computed.route
            curves = computed.curves
            motion = computed.motion
            leanStretches = computed.lean
            surfaceStretches = computed.surface
            elevation = computed.elevation
            slope = computed.slope
            slopePieces = computed.slopePieces
            timeSlopePieces = computed.timeSlopePieces
            points = computed.points
            timePoints = computed.timePoints
            cursor.reset(track: computed.track)
            joins = sharedLibrary.joins(of: ride)
        }
    }
}

extension RideDetailContent {
    /// What the detail's values depend on: the ride and its time series.
    struct DetailKey: Hashable {
        var id: UUID
        var parserVersion: Int
        var attachedSource: String?
        /// Inline values that change with the time series; the series itself is not read here,
        /// as iCloud may replace its file at any time (B-276).
        var distance: Double
        var elapsedTime: TimeInterval
        var overview: UInt64
        var importedAt: Date

        init(_ ride: Ride) {
            id = ride.id
            parserVersion = ride.parserVersion
            attachedSource = ride.attachedSourceName
            distance = ride.distance
            elapsedTime = ride.elapsedTime
            overview = ride.overviewRouteData.map { RideExchange.fingerprint(bytes: $0) } ?? 0
            importedAt = ride.importedAt
        }
    }

    /// Everything the detail derives from the time series, computed away from the main thread.
    struct DetailValues: Sendable {
        var route: [RoutePoint]
        var curves: [CurvatureAnalyzer.Piece]
        var motion: RideMotion?
        var lean: [RideMotion.LeanStretch]
        var surface: [RideMotion.SurfaceStretch]
        var elevation: RouteElevation.Result?
        var slope: RideSlope?
        var slopePieces: [RideSlope.Piece] = []
        var timeSlopePieces: [RideSlope.Piece] = []
        var points: [ChartPoint]
        var timePoints: [ChartPoint]
        var track: RideTrack

        nonisolated init(samplesData: Data?, kind: BikeKind) {
            let samples = samplesData.flatMap { try? PropertyListDecoder().decode([RideSample].self, from: $0) } ?? []
            route = RideSeries.route(from: samples)
            curves = CurvatureAnalyzer.analyze(samples).pieces
            motion = RideMotion(samples: samples, kind: kind)
            lean = RideMotion.leanStretches(samples, side: SideMeasure(kind: kind))
            surface = RideMotion.surfaceStretches(samples)
            elevation = RouteElevation.stretches(samples)
            points = RideSeries.chartPoints(from: samples)
            timePoints = RideSeries.chartPoints(from: samples, axis: .time)
            track = RideTrack(samples: samples)
            let steepness = RideSlope(samples: samples)
            if steepness.hasSlope {
                slope = steepness
                slopePieces = steepness.pieces(of: points)
                timeSlopePieces = steepness.pieces(of: timePoints)
            }
        }
    }

    struct SimilarCountKey: Hashable {
        var ride: UUID
        var ready: Bool
    }

    /// "Route: Pendeln" when the ride is on a saved route; a click lists the rides on it (B-121).
    @ViewBuilder
    private var routeLine: some View {
        if let routeID = similarity.routes?.routeOfRide[ride.id], let group = routeGroups.first(where: { $0.id == routeID }) {
            Button { onShowRoute(group.id) } label: {
                Label { Text("Route: \(group.name)") } icon: { Image(systemName: "point.3.connected.trianglepath.dotted") }
            }
            .buttonStyle(.plain)
            .foregroundStyle(Color.accentColor)
            .help(Text("Show the rides on this route in the list"))
        }
    }

    /// The map is a third of the window, between 200 and 340 points, so the text below keeps room.
    static func mapHeight(forWindow height: CGFloat) -> CGFloat {
        min(340, max(200, height * 0.36))
    }

    /// Map above, the rest below. The map stays in view, so the spot the charts point at never
    /// scrolls away (B-170); only what is below it scrolls.
    private func stackedLayout(height: CGFloat, canSplit: Bool) -> some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 12) {
                titleBlock
                map(canSplit: canSplit)
                    .frame(height: Self.mapHeight(forWindow: height))
            }
            .padding(.horizontal, 28)
            .padding(.top, 28)
            .padding(.bottom, 12)
            .column()
            Divider()
            ScrollView {
                content(figureSpacing: 32)
                    .padding(.horizontal, 28)
                    .padding(.vertical, 22)
                    .column()
            }
        }
    }

    /// A wide window (B-397): the map takes the whole height, name, figures and charts scroll beside it.
    private func besideLayout(columnRange: ClosedRange<Double>) -> some View {
        let column = min(max(columnWidth, columnRange.lowerBound), columnRange.upperBound)
        return HStack(spacing: 0) {
            map(canSplit: true)
                .padding(EdgeInsets(top: 28, leading: 20, bottom: 16, trailing: 14))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            ColumnResizeHandle(width: Binding(get: { column }, set: { columnWidth = $0 }), range: columnRange,
                               growsLeftwards: true)
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    titleBlock
                    content(figureSpacing: 20)
                }
                .padding(.horizontal, SideBySide.columnPadding)
                .padding(.bottom, 22)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            // Outside the scroll view: one that reaches the title bar draws a bar over this column only.
            .padding(.top, 28)
            .frame(width: column)
        }
    }

    /// PDF and GPX export, name, bike and source.
    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            // PDF export at the top left, as in the comparison (P-20).
            HStack(spacing: 8) {
                PDFExportButton(isExporting: exporting, isDisabled: points.isEmpty && route.isEmpty) { target in
                    Task { await exportPDF(target) }
                }
                // GPX export next to it (B-112, IMP-09).
                Button("Export as GPX…", systemImage: "point.topleft.down.to.point.bottomright.curvepath") {
                    GPXExport.save(ride)
                }
                .buttonStyle(.glass)
                .disabled(route.isEmpty)
                .help(Text("Save the track for komoot, a navigation device or another app"))
                // The rides on the same route (B-118, ROUTE-02).
                Button(action: onShowSimilar) {
                    Label {
                        if let similarCount, similarCount > 0 { Text("Similar Rides (\(similarCount))") } else { Text("Similar Rides") }
                    } icon: {
                        Image(systemName: "point.3.connected.trianglepath.dotted")
                    }
                }
                    .buttonStyle(.glass)
                    .disabled(!SimilarRidesFilter.canStart(from: ride))
                    .help(Text("Show the rides on this route in the list"))
                    .task(id: SimilarCountKey(ride: ride.id, ready: similarity.routes != nil)) {
                        similarCount = await similarity.countSimilar(
                            to: ride.id, threshold: RouteSimilarity.clampedThreshold(similarDefault))
                    }
            }
            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(ride.name).font(.largeTitle.bold())
                    Text(RideFormat.longDate(ride.startDate, timeZone: ride.timeZone))
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                RideBikeMenu(ride: ride)
                    .padding(.top, 6)
            }
            // Where a GPX ride comes from and why its totals are estimated (B-145).
            RideSourceLine(ride: ride)
            routeLine
        }
        .task(id: ride.id) {
            guard !ride.isSample else { tourModel = nil; return }
            let library = sharedLibrary
            let model = RideTourModel(rideID: ride.id, source: RideTourModel.Source(
                comparisonInput: { library.tourComparisonInput(rideID: $0) },
                suggestionInput: { library.tourSuggestionInput(rideID: $0) },
                choices: { library.tourChoices() },
                setTour: { library.setTour($0, forRide: $1) }))
            tourModel = model
            await model.reload()
        }
    }

    /// Switches between the map above and beside the charts; only there when the window is wide enough.
    private var sideBySideButton: some View {
        Button {
            sideBySide.toggle()
        } label: {
            Image(systemName: "rectangle.split.2x1")
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .tint(sideBySide ? Color.accentColor : nil)
        .help(Text("Show the map beside the charts"))
        .accessibilityLabel(Text("Show the map beside the charts"))
        .accessibilityValue(Text(sideBySide ? LocalizedStringKey("On") : LocalizedStringKey("Off")))
        .accessibilityAddTraits(.isToggle)
    }

    /// The route with its colourings and the buttons on it; the caller sets the size. `canSplit`:
    /// the window is wide enough to put the map beside the charts.
    private func map(canSplit: Bool) -> some View {
        // A colouring of the route (curves, lean angle, surface, height, slope) hides the new
        // stretches, which would cover it in red too (B-247, B-278).
        RideMapView(route: route, mapType: mapType, joins: joins,
                    newStretches: showsNew ? newPaths.result(for: ride)?.stretches ?? [] : [],
                    curves: colourByCurves ? curves : [], leanStretches: showsLean ? leanStretches : [],
                    side: motion?.side ?? .leanAngle,
                    surfaceStretches: showsSurface ? surfaceStretches : [],
                    curvyRoads: curvyRoads.set(enabled: showsCurvyRoads),
                    elevation: showsElevation ? elevation : nil,
                    slope: showsSlope ? slope?.stretches ?? [] : [],
                    tour: (tourModel?.tourLine ?? []).map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) },
                    deviations: (tourModel?.deviationLines ?? []).map { line in
                        line.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
                    })
            // A fresh map for each ride; route and new paths update it in place,
            // drawn in a fixed order (B-127).
            .id(ride.id)
            .overlay(alignment: .topTrailing) {
                HStack(spacing: 8) {
                    if canSplit {
                        sideBySideButton
                    }
                    MapCustomizeButton(mapType: $mapType)
                }
                .padding(12)
            }
            .overlay(alignment: .topLeading) {
                HStack(spacing: 8) {
                    // The new stretches (red) against the ones ridden before (blue), or a plain track (B-115, B-413).
                    if hasNewPaths {
                        let on = showsNew
                        Button {
                            colourByNew = !on
                            if colourByNew { colourByCurves = false; colourByLean = false; colourBySurface = false; colourByElevation = false; colourBySlope = false }
                        } label: {
                            Image(systemName: "sparkles")
                        }
                        .buttonStyle(.glass)
                        .buttonBorderShape(.circle)
                        .tint(on ? Color.accentColor : nil)
                        .help(Text("Mark new roads"))
                        .accessibilityLabel(Text("Mark new roads"))
                        .accessibilityValue(Text(on ? LocalizedStringKey("On") : LocalizedStringKey("Off")))
                        .accessibilityAddTraits(.isToggle)
                    }
                    if !curves.isEmpty {
                        Button {
                            colourByNew = false
                            colourByCurves.toggle()
                            if colourByCurves { colourByLean = false; colourBySurface = false; colourByElevation = false; colourBySlope = false }
                        } label: {
                            Image(systemName: "road.lanes.curved.right")
                        }
                        .buttonStyle(.glass)
                        .buttonBorderShape(.circle)
                        .tint(colourByCurves ? Color.accentColor : nil)
                        .help(Text("Color the route by curves"))
                        .accessibilityLabel(Text("Color the route by curves"))
                        .accessibilityValue(Text(colourByCurves ? LocalizedStringKey("On") : LocalizedStringKey("Off")))
                        .accessibilityAddTraits(.isToggle)
                    }
                    // One colouring at a time: curves or lean angle (B-247).
                    if !leanStretches.isEmpty {
                        let on = showsLean
                        Button {
                            colourByNew = false
                            colourByLean = !on
                            if colourByLean { colourByCurves = false; colourBySurface = false; colourByElevation = false; colourBySlope = false }
                        } label: {
                            Image(systemName: "angle")
                        }
                        .buttonStyle(.glass)
                        .buttonBorderShape(.circle)
                        .tint(on ? Color.accentColor : nil)
                        .help(motion?.side == .lateralAcceleration ? Text("Color the route by lateral acceleration")
                                                                   : Text("Color the route by lean angle"))
                        .accessibilityLabel(motion?.side == .lateralAcceleration ? Text("Color the route by lateral acceleration")
                                                                                 : Text("Color the route by lean angle"))
                        .accessibilityValue(Text(on ? LocalizedStringKey("On") : LocalizedStringKey("Off")))
                        .accessibilityAddTraits(.isToggle)
                    }
                    // Or by road surface (B-248).
                    if !surfaceStretches.isEmpty {
                        let on = showsSurface
                        Button {
                            colourByNew = false
                            colourBySurface = !on
                            if colourBySurface { colourByCurves = false; colourByLean = false; colourByElevation = false; colourBySlope = false }
                        } label: {
                            Image(systemName: "road.lanes")
                        }
                        .buttonStyle(.glass)
                        .buttonBorderShape(.circle)
                        .tint(on ? Color.accentColor : nil)
                        .help(Text("Color the route by road surface"))
                        .accessibilityLabel(Text("Color the route by road surface"))
                        .accessibilityValue(Text(on ? LocalizedStringKey("On") : LocalizedStringKey("Off")))
                        .accessibilityAddTraits(.isToggle)
                    }
                    // Or by height (B-063).
                    if elevation != nil {
                        let on = showsElevation
                        Button {
                            colourByNew = false
                            colourByElevation = !on
                            if colourByElevation { colourByCurves = false; colourByLean = false; colourBySurface = false; colourBySlope = false }
                        } label: {
                            Image(systemName: "mountain.2")
                        }
                        .buttonStyle(.glass)
                        .buttonBorderShape(.circle)
                        .tint(on ? Color.accentColor : nil)
                        .help(Text("Color the route by elevation"))
                        .accessibilityLabel(Text("Color the route by elevation"))
                        .accessibilityValue(Text(on ? LocalizedStringKey("On") : LocalizedStringKey("Off")))
                        .accessibilityAddTraits(.isToggle)
                    }
                    // Or by slope, on the map and in the elevation chart (B-396).
                    if slope != nil {
                        let on = showsSlope
                        Button {
                            colourByNew = false
                            colourBySlope = !on
                            if colourBySlope { colourByCurves = false; colourByLean = false; colourBySurface = false; colourByElevation = false }
                        } label: {
                            Image(systemName: "chart.line.uptrend.xyaxis")
                        }
                        .buttonStyle(.glass)
                        .buttonBorderShape(.circle)
                        .tint(on ? Color.accentColor : nil)
                        .help(Text("Color the route by slope"))
                        .accessibilityLabel(Text("Color the route by slope"))
                        .accessibilityValue(Text(on ? LocalizedStringKey("On") : LocalizedStringKey("Off")))
                        .accessibilityAddTraits(.isToggle)
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, RideMapView.topBelowScale)
            }
    }

    /// What scrolls below or beside the map: banners, key figures, details and charts.
    private func content(figureSpacing: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 22) {
            if ride.isSample {
                SampleRideBanner()
            }
            if ride.isMerged {
                MergedRideBanner(ride: ride, onSplit: onSplit)
            }
            if ride.isSample {
                Text("The route is moved and shortened by 500 m at the start and end; power, cadence and totals are real.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            let held = heldRecords
            if !held.isEmpty {
                RecordBanner(records: held, onShowRecords: onShowRecords)
            }
            let fresh = newPaths.result(for: ride)
            KeyFiguresGrid(ride: ride, records: Set(held.map(\.kind)), calories: calories, motion: motion, spacing: figureSpacing)
            if let fresh, !ride.isSample {
                NewPathsFigure(share: fresh.share, distance: fresh.share * ride.distance)
                    .frame(maxWidth: 420, alignment: .leading)
            }
            // The comparison with the planned tour, or the offer to compare (B-409, B-411); on a wide
            // window it lies beside the charts instead.
            if !tourCardBesideCharts { tourCard.frame(maxWidth: 520, alignment: .leading) }

            DisclosureGroup("Details", isExpanded: $showDetails) {
                DetailsGrid(ride: ride, records: Set(held.map(\.kind)))
                    .padding(.top, 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(14)
            .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 12))

            if tourCardBesideCharts {
                HStack(alignment: .top, spacing: 22) {
                    VStack(alignment: .leading, spacing: 22) { axisPicker; charts }
                    tourCard.frame(width: 360)
                }
            } else {
                axisPicker
                charts
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { contentWidth = $0 }
    }

    private var axisPicker: some View {
        Picker("Chart axis", selection: $chartAxis) {
            Text("Distance").tag(ChartAxis.distance)
            Text("Time").tag(ChartAxis.time)
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .fixedSize()
        .help(Text("What the charts show along the bottom"))
    }

    private var charts: some View {
        RideChartsView(ride: ride, points: chartPoints, axis: chartAxis, joins: joins, slopePieces: shownSlopePieces)
    }

    /// The comparison with the tour: only for a ride of the library.
    @ViewBuilder private var tourCard: some View {
        if let tourModel, !ride.isSample { RideTourCard(model: tourModel, onSelect: showDeviation) }
    }

    /// On a wide column the card lies right of the charts (B-411).
    private var tourCardBesideCharts: Bool { contentWidth >= 1000 && tourModel != nil && !ride.isSample }

    /// A tap on a deviation: holds the spot there, so the map and the charts show it (B-411).
    private func showDeviation(_ deviation: TourComparison.Deviation) {
        guard !deviation.points.isEmpty else { return }
        let point = deviation.points[deviation.points.count / 2]
        cursor.hold(nearestToLatitude: point.latitude, longitude: point.longitude)
    }

    /// The records this ride holds now, each with the best value of all other rides.
    private var heldRecords: [RecordBanner.Held] {
        // Records within the ride's own sport (B-288).
        let sport = ride.sport
        guard ride.countsInTotals(sport: sport) else { return [] }
        let calendar = GoalPeriod.calendar()
        let all = listedRides.filter { $0.countsInTotals(sport: sport) }.map(\.highlightRide)
        let kinds = RideRecords.kinds(heldBy: ride.id, in: RideRecords.records(all, calendar: calendar))
        guard !kinds.isEmpty else { return [] }
        let others = RideRecords.records(all.filter { $0.id != ride.id }, calendar: calendar)
        return kinds.map { kind in RecordBanner.Held(kind: kind, nextBest: others.first { $0.kind == kind }?.value) }
    }

    /// Whether the map marks the new stretches: chosen, and no colouring on the route (B-247, B-278).
    private var showsNew: Bool {
        colourByNew && hasNewPaths && !showsCurves && !showsLean && !showsSurface && !showsElevation && !showsSlope
    }
    private var hasNewPaths: Bool { newPaths.result(for: ride) != nil }
    /// Whether the map shows the route by lean angle (B-247).
    private var showsCurves: Bool { colourByCurves && !curves.isEmpty }
    private var showsLean: Bool { colourByLean && !colourByCurves && !colourBySurface && !colourByElevation && !showsSlope && !leanStretches.isEmpty }
    /// Whether the map shows the route by road surface (B-248).
    private var showsSurface: Bool { colourBySurface && !colourByCurves && !surfaceStretches.isEmpty }
    /// Whether the map shows the route by height (B-063).
    private var showsElevation: Bool { colourByElevation && !colourByCurves && !colourBySurface && elevation != nil }
    /// Whether the map and the elevation chart show the slope (B-396).
    private var showsSlope: Bool { colourBySlope && !colourByCurves && !colourBySurface && !colourByElevation && slope != nil }
    /// The elevation chart's pieces by slope for the chosen axis; empty draws it in one colour.
    private var shownSlopePieces: [RideSlope.Piece] {
        guard showsSlope else { return [] }
        return chartAxis == .time ? timeSlopePieces : slopePieces
    }

    private var chartPoints: [ChartPoint] { chartAxis == .time ? timePoints : points }

    private func exportPDF(_ target: PDFExport.Target) async {
        exporting = true
        defer { exporting = false }
        let report = RideReport(ride: ride, route: route, points: chartPoints, mapType: mapType, axis: chartAxis, joins: joins, calories: calories,
                                elevation: showsElevation ? elevation : nil,
                                slope: showsSlope ? slope?.stretches ?? [] : [], slopePieces: shownSlopePieces)
        PDFExport.deliver(await report.pdfData(), fileName: report.fileName, to: target)
    }
}

/// "Record: highest avg speed · next best 26.1 km/h" above the key figures (ADV-R2).
private struct RecordBanner: View {
    struct Held {
        let kind: RecordKind
        let nextBest: Double?
    }

    let records: [Held]
    let onShowRecords: () -> Void

    private var text: String {
        records.map { held in
            let title = HighlightsFormat.title(held.kind)
            guard let next = held.nextBest else { return title }
            return String(localized: "\(title) (next best \(HighlightsFormat.text(held.kind, next)))")
        }
        .joined(separator: " · ")
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "star.fill")
                .foregroundStyle(Color.accentColor)
                .accessibilityHidden(true)
            Text("\(Text(records.count == 1 ? "Record:" : "Records:").bold()) \(text)")
                .font(.callout)
            Spacer(minLength: 8)
            Button("All Records", action: onShowRecords)
                .buttonStyle(.link)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.accentColor.opacity(0.6)))
        .accessibilityElement(children: .combine)
    }
}

/// The key figures in the order of the Flow app (TOUR-03).
struct KeyFiguresGrid: View {
    let ride: Ride
    /// Records the ride holds; their figures get a badge (ADV-R2).
    var records: Set<RecordKind> = []
    var calories: CalorieModel = .fromWork
    /// Lean, acceleration and sprint from the motion sensors of the iPhone (B-247): a third row.
    var motion: RideMotion?
    /// Between the columns; less in the narrow column beside the map (B-397).
    var spacing: CGFloat = 32

    /// `nil` without power: the calories come from the work (B-145).
    private var kilocalories: Double? {
        ride.hasPowerData ? calories.kilocalories(workKilojoules: ride.workKilojoules, rideTime: ride.timerTime, on: ride.startDate) : nil
    }

    /// What a figure that is not there says under the dash, for rides from a GPX file only; a Bosch ride
    /// without a value stays with the dash.
    private var notInFile: String? { ride.source == .gpx ? String(localized: "Not in the file") : nil }

    /// Why a ride saves no CO₂ (B-284).
    private var noCO2Caption: String {
        switch ride.deviceKind {
        case .car: String(localized: "Not for a car")
        case .runningShoe: String(localized: "Not for running")
        default: String(localized: "Not for a motorcycle")
        }
    }

    private var co2: Double { ride.distance / 1000 * 0.159 }

    private static func g(_ value: Double) -> String { value.formatted(.number.precision(.fractionLength(2))) }
    private static func sprintSeconds(_ value: Double) -> String { value.formatted(.number.precision(.fractionLength(1))) }

    /// Ride time, distance, speed and ascent were computed from the GPS points (B-142).
    private var totalsEstimated: Bool { ride.summaryEstimatedFromGPS }

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: spacing, verticalSpacing: 20) {
            GridRow {
                Figure("Ride time", value: RideFormat.duration(ride.timerTime), approximate: totalsEstimated,
                       isRecord: records.contains(.longestDuration))
                Figure("Distance", value: RideFormat.distanceValue(ride.distance), unit: "km", approximate: totalsEstimated,
                       isRecord: records.contains(.longestDistance))
                Figure("Avg speed", value: RideFormat.speedValue(ride.averageSpeed), unit: "km/h", approximate: totalsEstimated,
                       isRecord: records.contains(.highestAverageSpeed))
                Figure("Ascent", value: ride.totalAscent.map(String.init) ?? "–", unit: "m", approximate: totalsEstimated,
                       caption: ride.totalAscent == nil ? notInFile : nil, isRecord: records.contains(.mostAscent))
            }
            if ride.sport == .vehicle {
                // A vehicle: no pedal power, cadence, calories or CO₂ (B-288, `DESIGN-SPORTARTEN.md`).
                GridRow {
                    Figure("Top speed", value: RideFormat.speedValue(ride.maxSpeed), unit: "km/h",
                           isRecord: records.contains(.highestSpeed))
                }
            } else {
            GridRow {
                Figure("Avg power", value: ride.averagePower.map(String.init) ?? "–", unit: "W",
                       caption: ride.averagePower == nil ? notInFile : nil, isRecord: records.contains(.highestAveragePower))
                Figure("Avg cadence", value: ride.averageCadence.map(String.init) ?? "–", unit: String(localized: "rpm"),
                       caption: ride.averageCadence == nil ? notInFile : nil)
                Figure("Calories", value: kilocalories.map { $0.formatted(.number.precision(.fractionLength(0))) } ?? "–", unit: "kcal",
                       estimated: kilocalories != nil, note: calories.note,
                       caption: kilocalories == nil && ride.source == .gpx ? String(localized: "Needs power data") : nil)
                if ride.sport != .cycling {
                    // A vehicle saves nothing against a car; running is not counted (B-284).
                    Figure("CO₂ saved", value: "–", unit: "kg", caption: noCO2Caption)
                } else {
                    Figure("CO₂ saved", value: co2.formatted(.number.precision(.fractionLength(1))), unit: "kg", estimated: true,
                           note: String(localized: "Calculated from the distance"),
                           caption: ride.source == .gpx ? String(localized: "From the distance") : nil)
                }
            }
            }
            if let motion {
                GridRow {
                    if motion.side == .lateralAcceleration {
                        // A car: the same values as lateral acceleration (B-287).
                        Figure("Max. Lateral Left", value: Self.g(motion.maxSideLeft), unit: "g")
                        Figure("Max. Lateral Right", value: Self.g(motion.maxSideRight), unit: "g")
                    } else {
                        Figure("Max. Lean Left", value: RideFormat.lean(motion.maxLeanLeft))
                        Figure("Max. Lean Right", value: RideFormat.lean(motion.maxLeanRight))
                    }
                    Figure("Max. Acceleration", value: motion.strongestAcceleration.map(Self.g) ?? "–", unit: "g")
                    Figure("Max. Braking", value: motion.strongestBraking.map(Self.g) ?? "–", unit: "g")
                }
                if motion.sprint != nil || motion.roughShare != nil {
                    GridRow {
                        if let sprint = motion.sprint {
                            Figure("0–\(Int(sprint.targetKmh)) km/h", value: Self.sprintSeconds(sprint.seconds), unit: "s")
                        }
                        if let share = motion.roughShare {
                            Figure("Uneven Surface", value: (share * 100).formatted(.number.precision(.fractionLength(0))), unit: "%")
                                .help(Text("Share of the distance on an uneven or rough surface"))
                        }
                    }
                }
            }
        }
    }
}

/// Additional figures (TOUR-05).
struct DetailsGrid: View {
    let ride: Ride
    /// Records the ride holds; their figures get a badge (ADV-R2, B-122).
    var records: Set<RecordKind> = []

    private var elevationRange: String {
        guard let lo = ride.minAltitude, let hi = ride.maxAltitude else { return "–" }
        return "\(Int(lo.rounded()))–\(Int(hi.rounded())) m"
    }

    /// "12.4 %", or a dash without altitude.
    private func grade(_ value: Double?) -> String {
        value.map { "\($0.formatted(.number.precision(.fractionLength(1)))) %" } ?? "–"
    }

    /// "Very curvy · 320 per km", or a dash for a ride without GPS.
    private var curviness: String {
        guard let perKm = ride.curvaturePerKm else { return "–" }
        return "\(Curviness(perKm: perKm).title) · \(Int(perKm.rounded())) \(String(localized: "per km"))"
    }

    /// Short rides are left out: a few junctions weigh too much on them.
    private var ratesCurviness: Bool { ride.distance >= Curviness.minimumDistanceForRecord }

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 32, verticalSpacing: 12) {
            GridRow {
                Detail("Total time", RideFormat.duration(ride.elapsedTime))
                Detail("Paused", RideFormat.duration(ride.pausedTime))
                Detail("Descent", "\(ride.totalDescent.map(String.init) ?? "–") m")
                Detail("Max speed", RideFormat.speed(ride.maxSpeed), isRecord: records.contains(.highestSpeed))
            }
            GridRow {
                Detail("Max power", "\(ride.maxPower.map(String.init) ?? "–") W", isRecord: records.contains(.highestPower))
                Detail("Max cadence", "\(ride.maxCadence.map(String.init) ?? "–") \(String(localized: "rpm"))",
                       isRecord: records.contains(.highestCadence))
                Detail("Work", ride.hasPowerData ? "\(Int(ride.workKilojoules.rounded())) kJ" : "–")
                Detail("Elevation min–max", elevationRange)
            }
            GridRow {
                Detail("Best 1-minute power", ride.bestPower1Min.map { "\($0) W" } ?? "–",
                       isRecord: records.contains(.bestPower1Min))
                if ratesCurviness {
                    Detail("Curviness", curviness, isRecord: records.contains(.mostCurves),
                           help: "Counts the tight and the gentle curves along the track per kilometre. Straight below 190, curvy from 190, very curvy from 270.")
                }
            }
            GridRow {
                Detail("Steepest climb", grade(ride.steepestClimb), isRecord: records.contains(.steepestClimb),
                       help: "The steepest stretch of 100 m, in percent.")
                Detail("Steepest descent", grade(ride.steepestDescent), isRecord: records.contains(.steepestDescent),
                       help: "The steepest stretch of 100 m, in percent.")
            }
        }
    }
}

private struct Detail: View {
    let label: LocalizedStringKey
    let value: String
    var isRecord = false
    var help: LocalizedStringKey = ""

    init(_ label: LocalizedStringKey, _ value: String, isRecord: Bool = false, help: LocalizedStringKey = "") {
        self.label = label
        self.value = value
        self.isRecord = isRecord
        self.help = help
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Text(label)
                if isRecord { RecordTag() }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            Text(verbatim: value).font(.body.weight(.medium)).monospacedDigit()
        }
        .help(help)
        .accessibilityElement(children: .combine)
    }
}

extension Curviness {
    /// "Straight", "Curvy" or "Very curvy".
    var title: String {
        switch self {
        case .straight: String(localized: "Straight road")
        case .curvy: String(localized: "Curvy")
        case .veryCurvy: String(localized: "Very curvy")
        }
    }
}

/// "★ Record" next to a figure that is one (ADV-R2).
private struct RecordTag: View {
    var body: some View {
        // Text in the primary colour, so it stays readable; the star carries the accent.
        HStack(spacing: 3) {
            Image(systemName: "star.fill").foregroundStyle(Color.accentColor)
            Text("Record").foregroundStyle(.primary)
        }
        .font(.caption2.bold())
        .padding(.horizontal, 6)
        .padding(.vertical, 1)
        .background(Color.accentColor.opacity(0.16), in: Capsule())
    }
}

private struct Figure: View {
    let label: LocalizedStringKey
    let value: String
    var unit: String = ""
    var estimated = false
    /// "≈" next to the label: the total comes from the GPS points of a GPX file (B-145).
    var approximate = false
    /// The text of the info next to an estimate.
    var note = String(localized: "Estimated from your pedal power")
    /// A line under the value, e.g. "Not in the file".
    var caption: String?
    var isRecord = false

    init(_ label: LocalizedStringKey, value: String, unit: String = "", estimated: Bool = false, approximate: Bool = false,
         note: String? = nil, caption: String? = nil, isRecord: Bool = false) {
        if let note { self.note = note }
        self.label = label
        self.value = value
        self.unit = unit
        self.estimated = estimated
        self.approximate = approximate
        self.caption = caption
        self.isRecord = isRecord
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Text(label)
                if approximate {
                    Text(verbatim: "≈")
                        .fontWeight(.bold)
                        .foregroundStyle(Color.estimate)
                        .help(Text("Totals estimated"))
                        .accessibilityLabel(Text("Totals estimated"))
                }
                if estimated {
                    Image(systemName: "info.circle")
                        .help(Text(verbatim: note))
                        .accessibilityLabel(Text(verbatim: note))
                }
                if isRecord { RecordTag() }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(verbatim: value).font(.system(size: 28, weight: .semibold))
                if !unit.isEmpty {
                    Text(verbatim: unit).foregroundStyle(.secondary)
                }
            }
            .monospacedDigit()
            if let caption {
                Text(verbatim: caption).font(.caption).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// When the map fits beside the charts (B-397): the column keeps room for the export buttons and
/// four figures in a row, the map stays at least as wide as a small map.
private enum SideBySide {
    static let defaultColumn = 620.0
    static let minimumColumn = 590.0
    static let minimumMap = 480.0
    static let columnPadding: CGFloat = 20

    /// How wide the column may be in a detail of this width; `nil` where both do not fit.
    static func columnRange(width: Double) -> ClosedRange<Double>? {
        width >= minimumColumn + minimumMap ? minimumColumn...(width - minimumMap) : nil
    }
}

private extension View {
    /// The reading width of the detail page, left aligned.
    func column() -> some View {
        frame(maxWidth: 1100, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
