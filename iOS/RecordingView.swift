import MapKit
import SwiftUI
import WattspurCore
import WattspurMap

/// The recording in full screen (B-211): the map with the track and the own position, below it (in
/// landscape on the left) the info window with speed, distance, time, Pause and Stop. Opened by
/// “Start Ride” in the overview and by “Navigate” in a planned tour; then the map shows the tour’s
/// line and the window the next turn (B-375, design “B” of B-374).
struct RecordingView: View {
    @Environment(Recorder.self) private var recorder
    @State private var ending = false
    /// “End navigation?” after the × of the hint (B-375).
    @State private var endingNavigation = false
    /// Figures or profile below the map and in the bar on the left (B-277).
    enum Page: Hashable { case figures, profile }
    @State private var page = Page.figures
    /// The right edge of the landscape bar on the screen: the elevation legend starts after it (B-325).
    @State private var barEdge: CGFloat = 270
    /// The map turns with the direction of travel instead of north up (B-280); remembered.
    @AppStorage(PhoneSettingsKey.recordingMapHeadingUp) private var headingUp = false
    /// The map tilted, in 3D (B-377); remembered, also while an OpenStreetMap style shows it flat.
    @AppStorage(PhoneSettingsKey.recordingMap3D) private var wantsTilt = false
    /// The direction the map points in while the direction of travel is up; kept while standing.
    @State private var mapHeading: Double?
    /// The track by height while recording (B-283); remembered.
    @AppStorage(PhoneSettingsKey.recordingTrackByElevation) private var byElevation = false
    /// The screen stays on while navigating (B-375); remembered.
    @AppStorage(PhoneSettingsKey.navigationKeepsScreenOn) private var keepsScreenOn = true
    /// The style of every map (B-226), chosen in the ride's detail or under More.
    @AppStorage(PhoneSettingsKey.mapType) private var mapType: RideMapType = .standard
    @Environment(\.isLandscape) private var isLandscape

    /// A planned tour is being navigated: the hint, its line, the direction of travel up.
    private var isNavigating: Bool { recorder.navigationTour != nil }

    var body: some View {
        Group {
            if isLandscape { landscape } else { portrait }
        }
        // Name and bike, then save, discard or keep riding (B-212). In landscape a window beside
        // the bar instead (B-243). Only its buttons close it: iOS also closes the sheet when the
        // iPhone turns, and the window has to stay open then.
        .sheet(isPresented: Binding(get: { ending && !isLandscape }, set: { _ in })) {
            if let recording = recorder.shown {
                SaveRecordingSheet(recording: recording) { ending = false }
                    .interactiveDismissDisabled()
            }
        }
        // “End ride” from Siri or a shortcut (B-225) does what Stop does: name the ride, then save.
        .onChange(of: recorder.endRequested, initial: true) { _, requested in
            if requested {
                ending = true
                recorder.endRequested = false
            }
        }
        .alert("End navigation?", isPresented: $endingNavigation) {
            Button("End Navigation") { recorder.endNavigation() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The recording goes on.")
        }
    }

    private var portrait: some View {
        VStack(spacing: 0) {
            map(coveredBottom: Self.windowOverlap)
            VStack(spacing: 10) {
                gpsStatus
                if recorder.isReady {
                    ReadyPanel()
                        .frame(height: 150)
                } else if let recording = recorder.shown {
                    if isNavigating {
                        NavigationHint(display: recorder.navigation, course: recorder.movement?.course) { endingNavigation = true }
                        Divider()
                    }
                    // Swipe from the figures to the profile of the ride so far (B-277).
                    // The page dots sit at the bottom: the figures keep room for them below (B-320).
                    TabView(selection: $page) {
                        RecordingFigures(recording: recording, isNavigating: isNavigating)
                            .padding(.bottom, Self.dotsRoom)
                            .frame(maxHeight: .infinity, alignment: .top)
                            .tag(Page.figures)
                        RecordingProfileView(recording: recording, tourHeights: recorder.navigationHeights,
                                             remaining: recorder.navigation?.remaining)
                            .padding(.bottom, Self.dotsRoom)
                            .tag(Page.profile)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .always))
                    .indexViewStyle(.page(backgroundDisplayMode: .always))
                    // The window is only as high as its figures; the profile needs more room.
                    .frame(height: Self.pageHeight(page, vehicle: recording.vehicle) + Self.dotsRoom)
                }
                buttons
            }
            .padding(.horizontal)
            .padding(.top, 14)
            .padding(.bottom, 8)
            .background {
                UnevenRoundedRectangle(topLeadingRadius: Self.windowOverlap, topTrailingRadius: Self.windowOverlap)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .shadow(color: .black.opacity(0.2), radius: 10, y: -4)
                    .ignoresSafeArea(edges: .bottom)
            }
            .overlay(alignment: .top) {
                if recorder.shown?.isPaused == true {
                    PausedBadge().offset(y: -12)
                }
            }
            // The window lies a little over the map, so its round corners show it.
            .padding(.top, -Self.windowOverlap)
            // Fixed heights hold the figures: very large type would not fit.
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        .animation(.snappy, value: page)
    }

    /// Landscape for the handlebar mount (B-243): the map over the whole screen, on the left an
    /// upright glass bar with the speed large, distance and time (without navigation also altitude and
    /// ascent), Pause and Stop at the bottom. Without navigation the bar sits at the bottom left, only
    /// as high as it needs (B-375).
    private var landscape: some View {
        let full = isNavigating || recorder.isReady
        return map(coveredBottom: 0)
            .overlay(alignment: full ? .leading : .bottomLeading) {
                VStack(alignment: .leading, spacing: 8) {
                    gpsStatus
                    if recorder.isReady {
                        ReadyPanel()
                        Spacer(minLength: 0)
                    } else if let recording = recorder.shown {
                        if isNavigating {
                            NavigationHint(display: recorder.navigation, course: recorder.movement?.course, compact: true) { endingNavigation = true }
                            Divider()
                        }
                        // Swipe from the figures to a small profile of the ride so far (B-277).
                        TabView(selection: $page) {
                            // Room for the page dots at the bottom, so they cover no figure (B-320).
                            LandscapeRecordingFigures(recording: recording, isNavigating: isNavigating)
                                .padding(.bottom, Self.dotsRoom)
                                .frame(maxHeight: .infinity, alignment: .top)
                                .tag(Page.figures)
                            RecordingProfileView(recording: recording, tourHeights: recorder.navigationHeights,
                                                 remaining: recorder.navigation?.remaining, compact: true)
                                .padding(.bottom, 26)
                                .tag(Page.profile)
                        }
                        .tabViewStyle(.page(indexDisplayMode: .always))
                        .indexViewStyle(.page(backgroundDisplayMode: .always))
                        .frame(height: full ? nil : Self.barPageHeight(recording.vehicle))
                    } else {
                        Spacer(minLength: 0)
                    }
                    buttons
                }
                .padding(14)
                .frame(width: 270)
                .frame(maxHeight: full ? .infinity : nil)
                .glassEffect(.regular, in: .rect(cornerRadius: 30))
                .padding(.vertical, 8)
                // The bar keeps clear of the camera side; the map under it does not.
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxX } action: { barEdge = $0 }
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            }
            .overlay(alignment: .trailing) {
                if ending, let recording = recorder.shown {
                    SaveRecordingSheet(recording: recording) { ending = false }
                        .frame(width: 420)
                        .clipShape(.rect(cornerRadius: 30))
                        .shadow(radius: 20)
                        .padding(.vertical, 8)
                        // Inside the safe area; it lies over the map's buttons while it is open.
                        .padding(.trailing, 8)
                        .transition(.move(edge: .trailing))
                }
            }
            .animation(.snappy, value: ending)
    }

    /// Points at the bottom of a page for the page dots.
    static let dotsRoom: CGFloat = 28
    /// How far the info window in portrait lies over the map: its corner radius.
    static let windowOverlap: CGFloat = 30

    /// The height of a page of the info window in portrait, without the dots: one row of figures, a
    /// car's lateral acceleration below it, or the profile.
    private static func pageHeight(_ page: Page, vehicle: RecordingVehicle) -> CGFloat {
        switch page {
        case .figures: vehicle == .car ? 146 : 76
        case .profile: 180
        }
    }

    /// The height of a page in the bar in landscape without navigation, dots included.
    private static func barPageHeight(_ vehicle: RecordingVehicle) -> CGFloat {
        (vehicle == .car ? 222 : 178) + dotsRoom
    }

    /// Why there is no position, or that the GPS is still settling.
    @ViewBuilder private var gpsStatus: some View {
        if let problem = recorder.logProblem {
            Label(problem, systemImage: "externaldrive.badge.exclamationmark")
                .font(.footnote)
                .foregroundStyle(.orange)
        }
        if let status = recorder.status {
            Label(status, systemImage: "location.slash")
                .font(.footnote)
                .foregroundStyle(.orange)
        } else if recorder.shown?.isWaitingForGPS == true, !recorder.isReady {
            // The first position has to be accurate (RideRecording.startAccuracy).
            Label("GPS is getting more accurate …", systemImage: "location.magnifyingglass")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    /// `coveredBottom`: how far the info window lies over the map’s lower edge.
    private func map(coveredBottom: CGFloat) -> some View {
        // Worked out once per drawing (B-365): before, the route of the ride so far was built up to
        // three times for every fix, thousands of points on a long car ride.
        let route = recorder.shown?.route
        // While navigating the track keeps its own colour beside the tour's line.
        let elevation = byElevation && !isNavigating ? route.flatMap(RouteElevation.stretches) : nil
        return RecordingMapView(mapType: mapType, segments: Self.segments(of: route),
                         colouring: elevation.map { .elevation($0.stretches) } ?? .plain,
                         perspective: perspective, heading: mapHeading,
                         center: recorder.movement.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) },
                         // In landscape the bar with the figures covers the left side.
                         coveredLeading: isLandscape ? barEdge : 0, coveredBottom: coveredBottom,
                         planned: recorder.navigationLine, marks: marks, controlsBeside: isLandscape)
        // In landscape the map covers the whole screen; what lies on it keeps clear of the camera
        // side (B-407).
        .ignoresSafeArea(edges: isLandscape ? .all : [])
        // The direction at once when the screen comes back, not only with the next movement.
        .onAppear { follow(recorder.movement) }
        .onChange(of: recorder.movement) { _, movement in
            follow(movement)
        }
        .onChange(of: perspective.headingUp) { _, on in
            mapHeading = nil
            if on { follow(recorder.movement) }
        }
        .overlay {
            // A column; where it would reach the buttons at the top right closer together, and where
            // that is not enough either in a row (B-377).
            ViewThatFits(in: .vertical) {
                VStack(spacing: 10) { mapButtons }
                VStack(spacing: 4) { mapButtons }
                HStack(spacing: 10) { mapButtons }
            }
            .padding(12)
            .padding(.bottom, creditRoom + coveredBottom)
            .padding(.top, isLandscape ? Self.topControlsRoomLandscape : Self.topControlsRoom)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            .ignoresSafeArea(edges: isLandscape ? .vertical : [])
            // The window beside the bar lies over them in landscape; none peeks out below it.
            .opacity(isLandscape && ending ? 0 : 1)
        }
        .overlay {
            if let elevation {
                ElevationLegend(scale: elevation.scale)
                    .padding(isLandscape ? 0 : 8)
                    // In landscape the bar with the figures covers the left side, camera side included (B-325).
                    .padding(.leading, isLandscape ? barEdge + 12 : 0)
                    .padding(.bottom, (isLandscape ? 12 : coveredBottom) + creditRoom)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                    // `barEdge` counts from the edge of the screen.
                    .ignoresSafeArea(edges: isLandscape ? .all : [])
            }
        }
        .overlay {
            // The credit of the ways, while a way computed from them is drawn (B-417): at the top, as
            // the bottom holds the credit of the map.
            if isNavigating, !recorder.wayBackLine.isEmpty {
                Text(verbatim: RoadDownload.credit)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.thinMaterial, in: .rect(cornerRadius: 10))
                    .frame(maxWidth: 240, alignment: .leading)
                    .padding(12)
                    .padding(.leading, isLandscape ? barEdge : 0)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .ignoresSafeArea(edges: isLandscape ? .all : [])
            }
        }
        .overlay {
            // The map style while riding (B-226), at the top right as on every other map. In landscape
            // iOS hides the status bar, so the clock and the battery sit above it (B-388).
            VStack(alignment: .trailing, spacing: 10) {
                if isLandscape { DeviceStatusPill() }
                MapTypeMenu(mapType: $mapType, size: 44)
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            .ignoresSafeArea(edges: isLandscape ? .vertical : [])
        }
    }

    /// What the navigation marks on the map (design B-374, states “B”): before the line is reached the
    /// distance to it at the own position and the start of the tour; off it the own position orange
    /// with the distance; at the destination a flag.
    private var marks: RecordingMapMarks {
        var marks = RecordingMapMarks()
        guard isNavigating, let stage = recorder.navigation?.stage else { return marks }
        switch stage {
        case .approaching(let metres):
            marks.note = metres.map { String(localized: "\(NavigationText.distance($0)) to the route") }
            marks.start = recorder.navigationLine.first
        case .offRoute(let metres):
            marks.note = metres.map(NavigationText.distance)
            marks.isOffRoute = true
            if let back = recorder.navigation?.back, let own = recorder.movement {
                let path = recorder.wayBackLine.isEmpty ? [back.target] : recorder.wayBackLine
                marks.way = [CLLocationCoordinate2D(latitude: own.latitude, longitude: own.longitude)]
                    + path.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) }
            }
        case .arrived:
            marks.goal = recorder.navigationLine.last
        case .onRoute:
            break
        }
        return marks
    }

    /// Without navigation colour by elevation, direction of travel up and, on Apple's maps, 2D/3D;
    /// while navigating 2D/3D and “screen on”. The column sits at the bottom right.
    @ViewBuilder private var mapButtons: some View {
        if !isNavigating {
            roundButton(on: byElevation, label: "Color the route by elevation") {
                byElevation.toggle()
            } symbol: {
                Image(systemName: "mountain.2")
            }
            roundButton(on: headingUp, label: "Direction of travel up") {
                change { $0.toggleHeadingUp() }
            } symbol: {
                Image(systemName: headingUp ? "location.north.line.fill" : "location.north.line")
            }
        }
        // The label names what a tap shows: “3D” on the flat map, “2D” on the tilted one (B-377).
        if perspective.canTilt {
            roundButton(on: perspective.tilted, label: "3D map", tinted: false) {
                // While navigating the direction of travel is up anyway; the choice without navigation stays.
                if isNavigating {
                    wantsTilt = !perspective.tilted
                } else {
                    change { $0.toggleTilt() }
                }
            } symbol: {
                Text(verbatim: perspective.tilted ? "2D" : "3D").font(.headline)
            }
        }
        if isNavigating {
            roundButton(on: keepsScreenOn, label: "Keep screen on") {
                keepsScreenOn.toggle()
            } symbol: {
                Image(systemName: keepsScreenOn ? "sun.max.fill" : "sun.max")
            }
        }
    }

    /// A round glass button on the map that switches something on and off; in the accent colour while
    /// on, if `tinted`.
    private func roundButton(on: Bool, label: LocalizedStringKey, tinted: Bool = true, action: @escaping () -> Void,
                             @ViewBuilder symbol: () -> some View) -> some View {
        Button(action: action) {
            symbol()
                .font(.title3)
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .tint(on && tinted ? Color.track : nil)
        .accessibilityLabel(Text(label))
        .accessibilityValue(Text(on ? LocalizedStringKey("On") : LocalizedStringKey("Off")))
        .accessibilityAddTraits(.isToggle)
    }

    /// Kept free above the buttons, beside the 12 pt around them: the button for the own position and
    /// the compass at the top right end about 165 pt from the top.
    private static let topControlsRoom: CGFloat = 154
    /// The same in landscape, where those two stand left of the map style button (B-407): only the
    /// clock and the map style button lie above, about 110 pt.
    private static let topControlsRoomLandscape: CGFloat = 104

    /// While navigating the direction of travel is always up (B-375).
    private var perspective: RecordingPerspective {
        RecordingPerspective(headingUp: headingUp || isNavigating, wantsTilt: wantsTilt, canTilt: mapType.offers3D)
    }

    /// Changes how the map looks at the ride and remembers both settings.
    private func change(_ action: (inout RecordingPerspective) -> Void) {
        var changed = perspective
        action(&changed)
        headingUp = changed.headingUp
        wantsTilt = changed.wantsTilt
    }

    /// Points at the bottom kept free for the credit of an OpenStreetMap style.
    private var creditRoom: CGFloat { mapType.tileSource == nil ? 0 : 30 }

    /// The track so far, one line per segment.
    private static func segments(of route: RideExchange.Route?) -> [[CLLocationCoordinate2D]] {
        (route?.segments ?? []).map { segment in
            zip(segment.latitude, segment.longitude).map { CLLocationCoordinate2D(latitude: $0, longitude: $1) }
        }
    }

    /// With the direction of travel up, the map turns to the course of the GPS; standing, it keeps its
    /// direction (B-280). North up, MapKit follows the position itself.
    private func follow(_ movement: Recorder.Movement?) {
        guard perspective.headingUp, let movement else { return }
        mapHeading = MapHeading.next(current: mapHeading, course: movement.course,
                                     courseAccuracy: movement.courseAccuracy, speed: movement.speed)
    }

    private var buttons: some View {
        HStack(spacing: isLandscape ? 10 : 16) {
            if recorder.isReady {
                // Auto-start (B-311): nothing recorded yet, so Cancel needs no question.
                Button { recorder.cancelReady() } label: {
                    Label("Cancel", systemImage: "xmark").frame(maxWidth: .infinity)
                }
                .tint(.gray)
            } else if recorder.shown?.isPaused == true {
                Button { recorder.resume() } label: {
                    Label("Resume", systemImage: "play.fill").frame(maxWidth: .infinity)
                }
                .tint(.green)
            } else {
                Button { recorder.pause() } label: {
                    Label("Pause", systemImage: "pause.fill").frame(maxWidth: .infinity)
                }
                .tint(.orange)
            }
            if !recorder.isReady {
                Button {
                    ending = true
                } label: {
                    Label("Stop", systemImage: "stop.fill").frame(maxWidth: .infinity)
                }
                .tint(.red)
            }
        }
        .buttonStyle(.glassProminent)
        // The bar in landscape is narrow: smaller buttons, so “Pause” and “Stop” stay on one line.
        .controlSize(isLandscape ? .regular : .large)
        .font(isLandscape ? .subheadline.weight(.semibold) : .headline)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
    }

    /// “Ride on 2 Nov 2026, 17:05”.
    static func defaultName(for date: Date) -> String {
        String(localized: "Ride on \(date.formatted(date: .abbreviated, time: .shortened))")
    }
}

/// Auto-start (B-311): the recording waits as “Ready” for the vehicle to move; time and figures
/// begin with the ride.
private struct ReadyPanel: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "hourglass")
                .font(.largeTitle)
                .foregroundStyle(Color.track)
            Text("Ready")
                .font(.title2.weight(.bold))
            Text("The ride begins when you drive off, above 10 km/h.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// The figures of the landscape bar (B-243): the speed large, then distance and time, and without
/// navigation altitude and ascent (B-375).
private struct LandscapeRecordingFigures: View {
    var recording: RideRecording
    var isNavigating: Bool

    /// A car's bar holds the lateral acceleration too, so everything is a little closer.
    private var isCar: Bool { recording.vehicle == .car }

    var body: some View {
        // Where the bar is short of room, as on a small iPhone while navigating with a line about
        // the GPS above, everything gets smaller instead of running into the page dots.
        ViewThatFits(in: .vertical) {
            figures(compact: isCar)
            figures(compact: true, speedSize: 36)
        }
    }

    private func figures(compact: Bool, speedSize: CGFloat? = nil) -> some View {
        VStack(alignment: .leading, spacing: compact ? 4 : 8) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("Speed")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Spacer()
                    if recording.isPaused { PausedBadge() }
                }
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(RideFormat.speedNumber(recording.currentSpeed))
                        .font(.system(size: speedSize ?? (compact ? 44 : 52), weight: .bold))
                        .monospacedDigit()
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                    Text(verbatim: "km/h")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
            }
            .accessibilityElement(children: .combine)
            Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: compact ? 2 : 6) {
                GridRow {
                    figure("Distance", RideFormat.distance(recording.distance))
                    RideTime(start: recording.startDate) { figure("Time", $0) }
                }
                if !isNavigating {
                    GridRow {
                        figure("Altitude", recording.lastPoint?.fix.altitude.map(RideFormat.altitude) ?? "–")
                        figure("Ascent", recording.ascent.map(RideFormat.ascent) ?? "–")
                    }
                }
            }
            if isCar {
                LateralBar(recording: recording)
            }
        }
    }

    private func figure(_ title: LocalizedStringKey, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title3.weight(.bold))
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// One row of the info window in portrait: the speed large, distance and time, and without
/// navigation the altitude (B-375). A car shows its lateral acceleration below.
private struct RecordingFigures: View {
    var recording: RideRecording
    var isNavigating: Bool

    var body: some View {
        VStack(spacing: 10) {
            // The titles in one line, the values centred below them, the speed the largest.
            HStack(alignment: .top, spacing: 8) {
                figure(Text("Speed km/h"), RideFormat.speedNumber(recording.currentSpeed), size: 40)
                figure(Text("Distance"), RideFormat.distance(recording.distance))
                RideTime(start: recording.startDate) { figure(Text("Time"), $0) }
                if !isNavigating {
                    figure(Text("Altitude"), recording.lastPoint?.fix.altitude.map(RideFormat.altitude) ?? "–")
                }
            }
            if recording.vehicle == .car {
                LateralBar(recording: recording)
            }
        }
    }

    private func figure(_ title: Text, _ value: String, size: CGFloat = 23) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            title
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.system(size: size, weight: .bold))
                .monospacedDigit()
                .frame(height: 48)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// The time since the ride began, drawn again every second.
private struct RideTime<Content: View>: View {
    var start: Date
    @ViewBuilder var content: (String) -> Content

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            content(Duration.seconds(context.date.timeIntervalSince(start)).formatted(.time(pattern: .hourMinuteSecond)))
        }
    }
}

private struct PausedBadge: View {
    var body: some View {
        Text("Paused")
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 3)
            .background(.orange, in: .capsule)
            .foregroundStyle(.white)
    }
}

/// A car's lateral acceleration while recording (B-287): the value of the last GPS point in g and a
/// bar from 0.5 g left to 0.5 g right, filled from the middle towards the side of the turn, like the
/// lean of a bike.
struct LateralBar: View {
    var recording: RideRecording
    static let reach = 0.5
    static var scaleText: String { "\(reach.formatted(.number.precision(.fractionLength(1)))) g" }

    /// In g, positive in a left turn; `nil` before the first value or while paused.
    private var lateral: Double? {
        guard !recording.isPaused, let lean = recording.lastPoint?.fix.motion?.lean else { return nil }
        return SideMeasure.lateralAcceleration.value(lean: lean)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text("Lateral Acceleration")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(verbatim: lateral.map { SideMeasure.lateralAcceleration.text(lean: atan($0) * 180 / .pi) } ?? "–")
                    .font(.title3.weight(.bold))
                    .monospacedDigit()
            }
            GeometryReader { proxy in
                let half = proxy.size.width / 2
                let share = min(abs(lateral ?? 0) / Self.reach, 1)
                ZStack(alignment: .leading) {
                    Capsule().fill(.quaternary)
                    // Left turn: from the middle to the left; right turn: from the middle to the right.
                    Capsule()
                        .fill(Color.indigo)
                        .frame(width: half * share)
                        .offset(x: (lateral ?? 0) > 0 ? half - half * share : half)
                    Rectangle().fill(.secondary).frame(width: 1.5).offset(x: half - 0.75)
                }
            }
            .frame(height: 10)
            .clipShape(.capsule)
            // The ends of the bar, in the device's language: “0,5 g” in German (B-320).
            HStack {
                Text(verbatim: Self.scaleText).font(.caption2).foregroundStyle(.secondary)
                Spacer()
                Text(verbatim: Self.scaleText).font(.caption2).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Lateral Acceleration"))
        .accessibilityValue(Text(verbatim: lateral.map { value in
            let side = value > 0 ? String(localized: "left") : value < 0 ? String(localized: "right") : ""
            return "\(SideMeasure.lateralAcceleration.text(lean: atan(value) * 180 / .pi)) \(side)"
        } ?? "–"))
    }
}
