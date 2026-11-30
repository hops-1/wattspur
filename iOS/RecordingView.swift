import MapKit
import SwiftUI
import WattspurCore
import WattspurMap

/// The recording in full screen (B-211, design C): the map with the track and the own position,
/// time, distance, speed and altitude, Pause and Stop. Opened by “Start Ride” in the overview.
struct RecordingView: View {
    @Environment(Recorder.self) private var recorder
    @State private var ending = false
    /// Figures or profile below the map and in the bar on the left (B-277).
    enum Page: Hashable { case figures, profile }
    @State private var page = Page.figures
    /// The right edge of the landscape bar on the screen: the elevation legend starts after it (B-325).
    @State private var barEdge: CGFloat = 270
    /// The map turns with the direction of travel instead of north up (B-280); remembered.
    @AppStorage(PhoneSettingsKey.recordingMapHeadingUp) private var headingUp = false
    /// The map tilted, in 3D (B-377); remembered, also while an OpenStreetMap style shows it flat.
    @AppStorage(PhoneSettingsKey.recordingMap3D) private var wantsTilt = false
    /// The direction the map points in while `headingUp`; kept while standing.
    @State private var mapHeading: Double?
    /// The track by height while recording (B-283); remembered.
    @AppStorage(PhoneSettingsKey.recordingTrackByElevation) private var byElevation = false
    /// The style of every map (B-226), chosen in the ride's detail or under More.
    @AppStorage(PhoneSettingsKey.mapType) private var mapType: RideMapType = .standard
    @Environment(\.isLandscape) private var isLandscape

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
    }

    private var portrait: some View {
        VStack(spacing: 0) {
            map
            VStack(spacing: 16) {
                gpsStatus
                if recorder.isReady {
                    ReadyPanel()
                        .frame(height: 210 + Self.dotsRoom)
                } else if let recording = recorder.shown {
                    // Swipe from the figures to the profile of the ride so far (B-277).
                    // The page dots sit at the bottom: the figures keep room for them below (B-320).
                    TabView(selection: $page) {
                        RecordingFigures(recording: recording)
                            .padding(.top, 28)
                            .padding(.bottom, Self.dotsRoom)
                            .frame(maxHeight: .infinity, alignment: .top)
                            .tag(Page.figures)
                        RecordingProfileView(recording: recording)
                            .padding(.bottom, Self.dotsRoom)
                            .tag(Page.profile)
                    }
                    .tabViewStyle(.page(indexDisplayMode: .always))
                    .indexViewStyle(.page(backgroundDisplayMode: .always))
                    // A car adds the bar of the lateral acceleration (B-287); every sport keeps room for the dots.
                    .frame(height: recording.vehicle == .car ? 330 : 210 + Self.dotsRoom)
                }
                buttons
            }
            .padding()
        }
    }

    /// Landscape for the handlebar mount (B-243, variant B2): the map over the whole screen, on the
    /// left an upright glass bar with the speed large, the average below it, distance, time,
    /// altitude and ascent in two by two, Pause and Stop at the bottom. Only values from the iPhone.
    private var landscape: some View {
        map
            .ignoresSafeArea()
            .overlay(alignment: .leading) {
                VStack(alignment: .leading, spacing: 10) {
                    gpsStatus
                    if recorder.isReady {
                        ReadyPanel()
                        Spacer(minLength: 0)
                    } else if let recording = recorder.shown {
                        // Swipe from the figures to a small profile of the ride so far (B-277).
                        TabView(selection: $page) {
                            // Room for the page dots at the bottom, so they cover no figure (B-320).
                            LandscapeRecordingFigures(recording: recording)
                                .padding(.bottom, Self.dotsRoom)
                                .frame(maxHeight: .infinity, alignment: .top)
                                .tag(Page.figures)
                            RecordingProfileView(recording: recording, compact: true)
                                .padding(.bottom, 26)
                                .tag(Page.profile)
                        }
                        .tabViewStyle(.page(indexDisplayMode: .always))
                        .indexViewStyle(.page(backgroundDisplayMode: .always))
                    } else {
                        Spacer(minLength: 0)
                    }
                    buttons
                }
                .padding(14)
                .frame(width: 250)
                .frame(maxHeight: .infinity)
                .glassEffect(.regular, in: .rect(cornerRadius: 30))
                .padding(.vertical, 8)
                // The bar keeps clear of the camera side; the map under it does not.
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxX } action: { barEdge = $0 }
            }
            .overlay(alignment: .trailing) {
                if ending, let recording = recorder.shown {
                    SaveRecordingSheet(recording: recording) { ending = false }
                        .frame(width: 440)
                        .clipShape(.rect(cornerRadius: 30))
                        .shadow(radius: 20)
                        .padding(.vertical, 8)
                        // Inside the safe area, so clear of the map's buttons at the top right.
                        .padding(.trailing, 8)
                        .transition(.move(edge: .trailing))
                }
            }
            .animation(.snappy, value: ending)
    }

    /// Points at the bottom of a page for the page dots.
    static let dotsRoom: CGFloat = 28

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

    private var map: some View {
        // Worked out once per drawing (B-365): before, the route of the ride so far was built up to
        // three times for every fix, thousands of points on a long car ride.
        let route = recorder.shown?.route
        let elevation = byElevation ? route.flatMap(RouteElevation.stretches) : nil
        return RecordingMapView(mapType: mapType, segments: Self.segments(of: route),
                         colouring: elevation.map { .elevation($0.stretches) } ?? .plain,
                         perspective: perspective, heading: mapHeading,
                         center: recorder.movement.map { CLLocationCoordinate2D(latitude: $0.latitude, longitude: $0.longitude) },
                         // In landscape the bar with the figures covers the left side.
                         coveredLeading: isLandscape ? barEdge : 0)
        // The direction at once when the screen comes back, not only with the next movement.
        .onAppear { follow(recorder.movement) }
        .onChange(of: recorder.movement) { _, movement in
            follow(movement)
        }
        .onChange(of: headingUp) { _, on in
            mapHeading = nil
            if on { follow(recorder.movement) }
        }
        .overlay(alignment: .bottomTrailing) {
            // A column; where it would reach the compass at the top right closer together, and where
            // that is not enough either in a row (B-377).
            ViewThatFits(in: .vertical) {
                VStack(spacing: 10) { mapButtons }
                VStack(spacing: 4) { mapButtons }
                HStack(spacing: 10) { mapButtons }
            }
            .padding(12)
            .padding(.bottom, creditRoom)
            .padding(.top, Self.topControlsRoom)
        }
        .overlay(alignment: .bottomLeading) {
            if let elevation {
                ElevationLegend(scale: elevation.scale)
                    .padding(isLandscape ? 0 : 8)
                    // In landscape the bar with the figures covers the left side, camera side included (B-325).
                    .padding(.leading, isLandscape ? barEdge + 12 : 0)
                    .padding(.bottom, (isLandscape ? 12 : 0) + creditRoom)
            }
        }
        .overlay(alignment: .topTrailing) {
            // The map style while riding (B-226), at the top right as on every other map. In landscape
            // iOS hides the status bar, so the clock and the battery sit above it (B-388).
            VStack(alignment: .trailing, spacing: 10) {
                if isLandscape { DeviceStatusPill() }
                MapTypeMenu(mapType: $mapType, size: 44)
            }
            .padding(12)
        }
    }

    /// Color by elevation, direction of travel up and, on Apple's maps, 2D/3D; the last one sits at
    /// the bottom right.
    @ViewBuilder private var mapButtons: some View {
        Button {
            byElevation.toggle()
        } label: {
            Image(systemName: "mountain.2")
                .font(.title3)
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .tint(byElevation ? Color.track : nil)
        .accessibilityLabel(Text("Color the route by elevation"))
        .accessibilityValue(Text(byElevation ? LocalizedStringKey("On") : LocalizedStringKey("Off")))
        .accessibilityAddTraits(.isToggle)
        Button {
            change { $0.toggleHeadingUp() }
        } label: {
            Image(systemName: headingUp ? "location.north.line.fill" : "location.north.line")
                .font(.title3)
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .tint(headingUp ? Color.track : nil)
        .accessibilityLabel(Text("Direction of travel up"))
        .accessibilityValue(Text(headingUp ? LocalizedStringKey("On") : LocalizedStringKey("Off")))
        .accessibilityAddTraits(.isToggle)
        // The label names what a tap shows: “3D” on the flat map, “2D” on the tilted one (B-377).
        if perspective.canTilt {
            Button {
                change { $0.toggleTilt() }
            } label: {
                Text(verbatim: perspective.tilted ? "2D" : "3D")
                    .font(.headline)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .accessibilityLabel(Text("3D map"))
            .accessibilityValue(Text(perspective.tilted ? LocalizedStringKey("On") : LocalizedStringKey("Off")))
            .accessibilityAddTraits(.isToggle)
        }
    }

    /// Kept free above the buttons, beside the 12 pt around them: the button for the own position and
    /// the compass at the top right end about 165 pt from the top.
    private static let topControlsRoom: CGFloat = 154

    private var perspective: RecordingPerspective {
        RecordingPerspective(headingUp: headingUp, wantsTilt: wantsTilt, canTilt: mapType.offers3D)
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
        guard headingUp, let movement else { return }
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

/// The figures of the landscape bar (B-243): the speed large with the average below, then
/// distance, time, altitude and ascent.
struct LandscapeRecordingFigures: View {
    var recording: RideRecording

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("Speed")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    Spacer()
                    if recording.isPaused {
                        Text("Paused")
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(.orange, in: .capsule)
                            .foregroundStyle(.white)
                    }
                }
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text(RideFormat.speedNumber(recording.currentSpeed))
                        .font(.system(size: 60, weight: .bold))
                        .monospacedDigit()
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                    Text(verbatim: "km/h")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                Text(verbatim: "Ø \(RideFormat.speed(recording.averageSpeed))")
                    .font(.footnote)
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            Divider()
            Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 8) {
                GridRow {
                    figure("Distance", RideFormat.distance(recording.distance))
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        figure("Time", Duration.seconds(context.date.timeIntervalSince(recording.startDate))
                            .formatted(.time(pattern: .hourMinuteSecond)))
                    }
                }
                GridRow {
                    figure("Altitude", recording.lastPoint?.fix.altitude.map(RideFormat.altitude) ?? "–")
                    figure("Ascent", recording.ascent.map(RideFormat.ascent) ?? "–")
                }
            }
            if recording.vehicle == .car {
                Divider()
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

/// Time, distance, speed and altitude in large type.
struct RecordingFigures: View {
    var recording: RideRecording

    var body: some View {
        Grid(horizontalSpacing: 16, verticalSpacing: 12) {
            GridRow {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    figure("Time", Duration.seconds(context.date.timeIntervalSince(recording.startDate))
                        .formatted(.time(pattern: .hourMinuteSecond)))
                }
                figure("Distance", RideFormat.distance(recording.distance))
            }
            GridRow {
                figure("Speed", RideFormat.speed(recording.currentSpeed))
                figure("Altitude", recording.lastPoint?.fix.altitude.map(RideFormat.altitude) ?? "–")
            }
            if recording.vehicle == .car {
                GridRow {
                    LateralBar(recording: recording)
                        .padding(12)
                        .glassEffect(.regular, in: .rect(cornerRadius: 16))
                        .gridCellColumns(2)
                }
            }
        }
        .overlay(alignment: .top) {
            if recording.isPaused {
                Text("Paused")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.orange, in: .capsule)
                    .foregroundStyle(.white)
                    .offset(y: -28)
            }
        }
    }

    private func figure(_ title: LocalizedStringKey, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.title.weight(.bold))
                .monospacedDigit()
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .glassEffect(.regular, in: .rect(cornerRadius: 16))
        .accessibilityElement(children: .combine)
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
