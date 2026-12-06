import MapKit
import SwiftUI
import WattspurCore
import WattspurMap

/// The map while recording (B-211, B-226): an `MKMapView` in the chosen map style with the track so far
/// and the own position. North up it follows the position itself; with the direction of travel up
/// (B-280) the app turns it to the course of the GPS, keeps the zoom the rider chose and puts the own
/// position in the lower third, flat or tilted in 3D (B-377). While navigating it also shows the line
/// of the planned tour below the track and the marks of the navigation (B-375).
struct RecordingMapView: View {
    var mapType: RideMapType
    /// The track so far, one line per recording segment.
    var segments: [[CLLocationCoordinate2D]]
    var colouring: RouteColouring
    var perspective: RecordingPerspective
    /// Where the map points while the direction of travel is up; `nil` before the GPS knows a course.
    var heading: Double?
    /// The position the map centres on while turned.
    var center: CLLocationCoordinate2D?
    /// The width at the left that something lies over (the figures in landscape): while turned, the
    /// own position sits in the middle of the rest.
    var coveredLeading: CGFloat = 0
    /// The height at the bottom that the info window lies over in portrait.
    var coveredBottom: CGFloat = 0
    /// The line of the planned tour being navigated; empty without navigation.
    var planned: [CLLocationCoordinate2D] = []
    var marks = RecordingMapMarks()
    /// The button for the own position and the compass stand left of the map style button instead of
    /// below it: in landscape, where the height is short (B-407).
    var controlsBeside = false
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    /// The zoom the rider chose, kept while the map is taken down in the background.
    @State private var distance = RecordingMapZoom.standardDistance

    var body: some View {
        // In the background the map is taken down and gives its memory back (B-382): with its tiles it
        // was the largest part of the app, and iOS ends the app that holds the most when the camera
        // needs memory (B-380). It comes back with the rider's zoom when the app is in front again.
        if scenePhase == .background {
            Color(.systemBackground)
        } else {
            map
        }
    }

    private var map: some View {
        RecordingMapRepresentable(mapType: mapType, segments: segments, colouring: colouring,
                                  perspective: perspective, heading: heading, center: center,
                                  coveredLeading: coveredLeading, coveredBottom: coveredBottom, planned: planned,
                                  marks: marks, controlsBeside: controlsBeside, dark: colorScheme == .dark,
                                  phase: scenePhase, distance: $distance)
            .overlay(alignment: .bottomTrailing) {
                // At the bottom right as on every other map; the buttons and the legend leave room for it.
                if let source = mapType.tileSource {
                    TileAttribution(source: source)
                        .padding(.trailing, 6)
                        .padding(.bottom, 4 + coveredBottom)
                }
            }
    }
}

/// What the navigation marks on the recording map (B-375).
struct RecordingMapMarks: Equatable {
    /// Beside the own position, e.g. “350 m to the route”.
    var note: String?
    /// The own position is shown in orange.
    var isOffRoute = false
    /// The start of the tour, while the ride is on its way to it.
    var start: CLLocationCoordinate2D?
    /// A flag at the destination, once reached.
    var goal: CLLocationCoordinate2D?
    /// The way back while off the route (B-378): a dotted line from the own position to the nearest
    /// place of the route ahead.
    var way: (from: CLLocationCoordinate2D, to: CLLocationCoordinate2D)?

    static func == (a: Self, b: Self) -> Bool {
        func same(_ x: CLLocationCoordinate2D?, _ y: CLLocationCoordinate2D?) -> Bool {
            x?.latitude == y?.latitude && x?.longitude == y?.longitude
        }
        return a.note == b.note && a.isOffRoute == b.isOffRoute && same(a.start, b.start) && same(a.goal, b.goal)
            && same(a.way?.from, b.way?.from) && same(a.way?.to, b.way?.to)
    }
}

private struct RecordingMapRepresentable: UIViewRepresentable {
    let mapType: RideMapType
    let segments: [[CLLocationCoordinate2D]]
    let colouring: RouteColouring
    let perspective: RecordingPerspective
    let heading: Double?
    let center: CLLocationCoordinate2D?
    let coveredLeading: CGFloat
    let coveredBottom: CGFloat
    let planned: [CLLocationCoordinate2D]
    let marks: RecordingMapMarks
    let controlsBeside: Bool
    let dark: Bool
    /// Only here so the map draws at once when the app comes back, also standing without a new position.
    let phase: ScenePhase
    /// The rider's zoom in metres from the ground; kept outside the map, which is rebuilt.
    @Binding var distance: Double

    func makeCoordinator() -> Coordinator { Coordinator(distance: $distance) }

    func makeUIView(context: Context) -> RecordingMKMapView {
        let map = RecordingMKMapView()
        map.delegate = context.coordinator
        map.pointOfInterestFilter = .excludingAll
        map.isPitchEnabled = false
        map.showsUserLocation = true
        map.showsCompass = false
        map.setUserTrackingMode(.follow, animated: false)
        context.coordinator.watchZooming(map)
        map.addControls(beside: controlsBeside)
        return map
    }

    func updateUIView(_ map: RecordingMKMapView, context: Context) {
        let coordinator = context.coordinator
        if coordinator.mapType != mapType {
            coordinator.mapType = mapType
            map.show(mapType)
        }
        // The tour's line first: the track lies on top of it.
        coordinator.draw(map, planned: planned, dark: dark)
        coordinator.draw(map, segments: segments, colouring: colouring, dark: dark, tilted: perspective.tilted)
        coordinator.show(marks, on: map)
        map.coveredLeading = coveredLeading
        map.coveredBottom = coveredBottom
        map.placeControls(beside: controlsBeside)
        map.lowersCenter = perspective.headingUp
        // A new size or other margins (the iPhone turned) move the position: put it back at once.
        map.placeCamera = { [weak map, weak coordinator] in
            guard let map, let coordinator else { return }
            coordinator.turn(map, perspective: perspective, heading: heading, center: center)
        }
        // Not within this update: moving the camera lays out MapKit's compass, which makes SwiftUI
        // draw again from inside the update; the app hung in a cycle (iPad in 3D, B-377).
        DispatchQueue.main.async { [weak map] in map?.placeCamera() }
    }

    final class Coordinator: NSObject, MKMapViewDelegate, UIGestureRecognizerDelegate {
        var mapType: RideMapType?
        var drawingKey: String?
        /// The track in pieces (B-365), by segment and first point, with the last point each was drawn
        /// to: the last point of the track may still move (`RideRecording.route` keeps it in any case).
        private var pieces: [String: (end: Int, last: CLLocationCoordinate2D?, overlays: [any MKOverlay])] = [:]
        private var style: String?
        private var lastDraw = Date.distantPast
        /// The zoom the rider chose, in metres from the ground, kept while the map turns and while it is
        /// taken down in the background (B-382).
        private var zoom: Binding<Double>
        private var distance: Double {
            get { zoom.wrappedValue }
            set { if zoom.wrappedValue != newValue { zoom.wrappedValue = newValue } }
        }

        init(distance: Binding<Double>) {
            zoom = distance
        }
        private var turned = false
        /// The direction of travel is to be up, perhaps before the first position.
        private var wantsTurn = false
        private var tilted = false
        /// While the app sets the camera: the rider's pinch with the zoom it started from, and the last
        /// tap that zoomed.
        private var pinch: (recognizer: UIPinchGestureRecognizer, start: Double)?
        private var tappedAt = Date.distantPast
        /// What the turned camera was last set to.
        private struct Shot: Equatable {
            var heading: Double
            var latitude: Double
            var longitude: Double
            var pitch: Double
            var frame: RecordingMKMapView.Frame
            var distance: Double
        }
        private var lastShot: Shot?

        /// The tour's line, drawn once, below everything the app draws.
        private var plannedLine: (key: String, line: PlannedLine)?
        private var marks = RecordingMapMarks()
        private var points: [NavigationPoint] = []
        private var backLine: BackLine?

        func draw(_ map: MKMapView, planned: [CLLocationCoordinate2D], dark: Bool) {
            let key = "\(planned.count)|\(dark)"
            guard key != plannedLine?.key, planned.count > 1 || plannedLine != nil else { return }
            if let old = plannedLine?.line { map.removeOverlay(old) }
            plannedLine = nil
            guard planned.count > 1 else { return }
            let line = PlannedLine([MKPolyline(coordinates: planned, count: planned.count)])
            line.dark = dark
            if let tiles = map.overlays.first(where: { $0 is CachingTileOverlay }) {
                map.insertOverlay(line, above: tiles)
            } else {
                map.insertOverlay(line, at: 0, level: map.drawnOverlayLevel)
            }
            plannedLine = (key, line)
        }

        func show(_ marks: RecordingMapMarks, on map: MKMapView) {
            guard marks != self.marks else { return }
            self.marks = marks
            (map.view(for: map.userLocation) as? OwnPositionView)?.show(marks)
            map.removeAnnotations(points)
            points = [marks.start.map { NavigationPoint(coordinate: $0, isGoal: false) },
                      marks.goal.map { NavigationPoint(coordinate: $0, isGoal: true) }].compactMap { $0 }
            map.addAnnotations(points)
            if let old = backLine { map.removeOverlay(old) }
            backLine = marks.way.map { way in
                let line = BackLine(coordinates: [way.from, way.to], count: 2)
                map.addOverlay(line, level: map.drawnOverlayLevel)
                return line
            }
        }

        func mapView(_ mapView: MKMapView, viewFor annotation: any MKAnnotation) -> MKAnnotationView? {
            if annotation is MKUserLocation {
                let view = OwnPositionView(annotation: annotation, reuseIdentifier: "own")
                view.show(marks)
                return view
            }
            guard let point = annotation as? NavigationPoint else { return nil }
            return Self.view(of: point)
        }

        /// A green dot at the start of the tour, a flag at its destination.
        private static func view(of point: NavigationPoint) -> MKAnnotationView {
            let view: MKAnnotationView
            if point.isGoal {
                let flag = MKMarkerAnnotationView(annotation: point, reuseIdentifier: nil)
                flag.glyphImage = UIImage(systemName: "flag.checkered")
                flag.markerTintColor = .systemGreen
                view = flag
            } else {
                view = MKAnnotationView(annotation: point, reuseIdentifier: nil)
                let dot = UIView(frame: CGRect(x: 0, y: 0, width: 22, height: 22))
                dot.backgroundColor = .systemGreen
                dot.layer.cornerRadius = 11
                dot.layer.borderColor = UIColor.white.cgColor
                dot.layer.borderWidth = 3
                view.frame = dot.frame
                view.addSubview(dot)
            }
            view.displayPriority = .required
            view.isAccessibilityElement = true
            view.accessibilityLabel = point.isGoal ? String(localized: "Destination") : String(localized: "Start of the tour")
            return view
        }

        /// The track grows with every fix. Plain, only its last piece is drawn again, so MapKit keeps
        /// the tiles of the rest (B-365); coloured by height the colours come from the whole ride, so
        /// it is drawn as one line, at most every few seconds. Hidden or hot, the map waits. On the tilted
        /// map MapKit's own lines draw it (B-377).
        func draw(_ map: MKMapView, segments: [[CLLocationCoordinate2D]], colouring: RouteColouring, dark: Bool,
                  tilted: Bool) {
            guard UIApplication.shared.applicationState == .active else { return }
            let key = "\(segments.map(\.count))|\(colouring.key)|\(dark)|\(tilted)"
            guard key != drawingKey else { return }
            let plain = if case .plain = colouring { true } else { false }
            let style = "\(plain)|\(dark)|\(tilted)"
            let restyled = style != self.style
            let interval = RecordingMapPace.interval(thermal: ProcessInfo.processInfo.thermalState, plain: plain)
            guard restyled || Date.now.timeIntervalSince(lastDraw) >= interval else { return }
            drawingKey = key
            lastDraw = .now
            if restyled {
                self.style = style
                map.removeOverlays(pieces.values.flatMap(\.overlays))
                pieces = [:]
            }
            let colors = RouteColors.phone(dark: dark)
            guard plain else {
                let old = pieces.values.flatMap(\.overlays)
                pieces = [:]
                if segments.contains(where: { $0.count > 1 }) {
                    let overlays: [any MKOverlay] = tilted
                        ? TrackLine.track(colouring.pieces(dark: dark, colors: colors), casing: segments)
                        : [RideRouteOverlay(segments: segments, colouring: colouring, dark: dark, colors: colors)]
                    map.addOverlays(overlays, level: map.drawnOverlayLevel)
                    pieces["all"] = (0, nil, overlays)
                }
                map.removeOverlays(old)
                return
            }
            var wanted = Set<String>()
            for (index, segment) in segments.enumerated() {
                for range in RecordingTrackChunks.ranges(count: segment.count) where range.count > 1 {
                    let id = "\(index)|\(range.lowerBound)"
                    wanted.insert(id)
                    let last = segment[range.upperBound - 1]
                    if let drawn = pieces[id], drawn.end == range.upperBound, drawn.last?.latitude == last.latitude,
                       drawn.last?.longitude == last.longitude { continue }
                    let old = pieces[id]?.overlays ?? []
                    let points = Array(segment[range])
                    let overlays: [any MKOverlay] = tilted
                        ? TrackLine.track([(colors.accent, points)], casing: [points])
                        : [RideRouteOverlay(segments: [points], colouring: .plain, dark: dark, colors: colors,
                                            flatEnds: true)]
                    map.addOverlays(overlays, level: map.drawnOverlayLevel)
                    // The new line first, then the old one away, so the track never blinks.
                    map.removeOverlays(old)
                    pieces[id] = (range.upperBound, last, overlays)
                }
            }
            for (id, piece) in pieces where !wanted.contains(id) {
                map.removeOverlays(piece.overlays)
                pieces[id] = nil
            }
        }

        /// Notices the rider's own zooming beside MapKit's gestures: while the app moves the camera,
        /// the zoom it keeps comes from these (B-377). North up it comes from the map as before.
        func watchZooming(_ map: MKMapView) {
            let pinch = UIPinchGestureRecognizer(target: self, action: #selector(pinched))
            let doubleTap = UITapGestureRecognizer(target: self, action: #selector(tappedIn))
            doubleTap.numberOfTapsRequired = 2
            let twoFingers = UITapGestureRecognizer(target: self, action: #selector(tappedOut))
            twoFingers.numberOfTouchesRequired = 2
            for gesture in [pinch, doubleTap, twoFingers] {
                gesture.delegate = self
                gesture.cancelsTouchesInView = false
                map.addGestureRecognizer(gesture)
            }
        }

        @objc private func pinched(_ recognizer: UIPinchGestureRecognizer) {
            guard turned else { return }
            if recognizer.state == .began { pinch = (recognizer, distance) }
            guard let pinch else { return }
            distance = RecordingMapZoom.zoomed(pinch.start, by: recognizer.scale, tilted: tilted)
            if recognizer.state != .began, recognizer.state != .changed { self.pinch = nil }
        }

        @objc private func tappedIn() { tapped(2) }
        @objc private func tappedOut() { tapped(0.5) }

        private func tapped(_ scale: Double) {
            guard turned else { return }
            tappedAt = .now
            distance = RecordingMapZoom.zoomed(distance, by: scale, tilted: tilted)
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                               shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }

        /// While the rider pinches, and just after a tap that zooms, the camera is theirs.
        private var riderIsZooming: Bool {
            let pinching = pinch.map { [.began, .changed].contains($0.recognizer.state) } ?? false
            return pinching || Date.now.timeIntervalSince(tappedAt) < 0.4
        }

        /// Direction of travel up: centre on the position (the margins put it in the lower third), turn
        /// to `heading` and tilt in 3D. North up again: follow the position as MapKit does it.
        func turn(_ map: RecordingMKMapView, perspective: RecordingPerspective, heading: Double?,
                  center: CLLocationCoordinate2D?) {
            wantsTurn = perspective.headingUp
            // Only in 3D: elsewhere two fingers must not tilt the map.
            if perspective.tilted { map.isPitchEnabled = true }
            guard perspective.headingUp, let center else {
                // North up, still showing the whole world (B-363): after a crash the recording goes on
                // before MapKit's follow mode zooms in, and the map stayed that wide. Zoom to the position.
                if !turned, let center, RecordingMapZoom.showsTooMuch(map.camera.centerCoordinateDistance) {
                    // The rider's zoom when the map comes back from the background (B-382).
                    map.setCamera(MKMapCamera(lookingAtCenter: center, fromDistance: distance,
                                              pitch: 0, heading: 0), animated: false)
                    map.setUserTrackingMode(.follow, animated: false)
                }
                if turned {
                    turned = false
                    tilted = false
                    lastShot = nil
                    // Following keeps the turn, so north goes up first, as with SwiftUI's map before.
                    let camera = map.camera.copy() as? MKMapCamera ?? map.camera
                    camera.heading = 0
                    camera.pitch = 0
                    camera.centerCoordinateDistance = distance
                    UIView.animate(withDuration: 0.4, animations: { map.camera = camera }) { [weak self] _ in
                        // Turned again meanwhile: the camera stays with the direction of travel.
                        guard self?.turned == false else { return }
                        map.isPitchEnabled = false
                        map.setUserTrackingMode(.follow, animated: true)
                    }
                }
                return
            }
            // Standing before the first course, the map keeps the direction it has.
            let shot = Shot(heading: heading ?? map.camera.heading, latitude: center.latitude,
                            longitude: center.longitude, pitch: perspective.pitch, frame: map.frameInfo,
                            distance: RecordingMapZoom.cameraDistance(rider: distance, tilted: perspective.tilted))
            guard shot != lastShot, !map.bounds.isEmpty, !riderIsZooming else { return }
            // A new map (also back from the background) or a new frame jumps there; a ride glides.
            let jumps = RecordingMapZoom.showsTooMuch(map.camera.centerCoordinateDistance)
                || lastShot.map { $0.frame != shot.frame } == true
            lastShot = shot
            tilted = perspective.tilted
            if !turned {
                turned = true
                map.setUserTrackingMode(.none, animated: false)
            }
            let camera = MKMapCamera(lookingAtCenter: center, fromDistance: shot.distance, pitch: shot.pitch,
                                     heading: shot.heading)
            let flat = !perspective.tilted
            guard !jumps else {
                map.camera = camera
                if flat { map.isPitchEnabled = false }
                return
            }
            UIView.animate(withDuration: 0.8, delay: 0,
                           options: [.curveLinear, .beginFromCurrentState, .allowUserInteraction]) {
                map.camera = camera
            } completion: { [weak self] finished in
                if flat, finished, self?.tilted == false { map.isPitchEnabled = false }
            }
        }

        func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
            // The world view of a fresh map is not a zoom the rider chose (B-363); it keeps the last one,
            // also the one from before the map was taken down in the background (B-382).
            let current = mapView.camera.centerCoordinateDistance
            // While turned the app sets the camera itself, closer in 3D, and the zoom follows the rider's
            // gestures (`watchZooming`).
            if !turned, !wantsTurn, !RecordingMapZoom.showsTooMuch(current) { distance = current }
        }

        func mapView(_ mapView: MKMapView, rendererFor overlay: any MKOverlay) -> MKOverlayRenderer {
            (overlay as? TrackLine)?.renderer() ?? (overlay as? PlannedLine)?.renderer()
                ?? (overlay as? BackLine)?.renderer()
                ?? MapRenderers.renderer(for: overlay)
        }
    }
}

/// A line of the track on the tilted map (B-377). MapKit's own renderer keeps its width on the screen
/// there; ours draws tile by tile, which made the line wide far away and thin close by.
private final class TrackLine: MKMultiPolyline {
    private var color = UIColor.white
    private var width: CGFloat = 0
    private var cap = CGLineCap.round

    /// The white outline under the whole `casing`, then one overlay per colour, as `RideRouteRenderer`
    /// draws them; no line across a gap in the track (B-309).
    static func track(_ pieces: [(color: CGColor, coordinates: [CLLocationCoordinate2D])],
                      casing: [[CLLocationCoordinate2D]]) -> [TrackLine] {
        func line(_ stretches: [[CLLocationCoordinate2D]], _ color: UIColor, width: CGFloat, cap: CGLineCap) -> TrackLine {
            let line = TrackLine(stretches.flatMap(TrackGap.split).map { MKPolyline(coordinates: $0, count: $0.count) })
            line.color = color
            line.width = width
            line.cap = cap
            return line
        }
        // Flat ends: a round end of the next piece's outline would cover the piece before (B-365).
        let outline = line(casing, .white, width: 8, cap: .butt)
        // One overlay per colour, in the order they appear, so the same colour stays on top.
        var colors: [UIColor] = []
        var stretches: [UIColor: [[CLLocationCoordinate2D]]] = [:]
        for piece in pieces {
            let color = UIColor(cgColor: piece.color)
            if stretches[color] == nil { colors.append(color) }
            stretches[color, default: []].append(piece.coordinates)
        }
        return [outline] + colors.map { line(stretches[$0] ?? [], $0, width: 4.5, cap: .round) }
    }

    func renderer() -> MKOverlayRenderer {
        let renderer = MKMultiPolylineRenderer(multiPolyline: self)
        renderer.strokeColor = color
        renderer.lineWidth = width
        renderer.lineCap = cap
        renderer.lineJoin = .round
        return renderer
    }
}

/// The line of the planned tour (B-375, design “A”): about three times as wide as the track, blue and
/// half transparent. MapKit's renderer, so it keeps its width on the tilted map too.
private final class PlannedLine: MKMultiPolyline {
    var dark = false

    func renderer() -> MKOverlayRenderer {
        let renderer = MKMultiPolylineRenderer(multiPolyline: self)
        renderer.strokeColor = UIColor(PlannedTourColor.line(dark ? .dark : .light)).withAlphaComponent(0.55)
        renderer.lineWidth = 14
        renderer.lineCap = .round
        renderer.lineJoin = .round
        return renderer
    }
}

/// The way back to the route (B-378, design “B”): a dotted orange line, as the crow flies.
private final class BackLine: MKPolyline {
    func renderer() -> MKOverlayRenderer {
        let renderer = MKPolylineRenderer(polyline: self)
        renderer.strokeColor = .systemOrange
        renderer.lineWidth = 4
        renderer.lineDashPattern = [1, 9]
        renderer.lineCap = .round
        return renderer
    }
}

/// The start of the tour (a green dot) or its destination (a flag).
private final class NavigationPoint: NSObject, MKAnnotation {
    let coordinate: CLLocationCoordinate2D
    let isGoal: Bool

    init(coordinate: CLLocationCoordinate2D, isGoal: Bool) {
        self.coordinate = coordinate
        self.isGoal = isGoal
    }
}

/// The own position with what the navigation says about it (B-375): orange off the route, and the
/// distance to the route beside it.
private final class OwnPositionView: MKUserLocationView {
    private let note = NoteLabel()

    func show(_ marks: RecordingMapMarks) {
        tintColor = marks.isOffRoute ? .systemOrange : .systemBlue
        if note.superview == nil { addSubview(note) }
        note.isHidden = marks.note == nil
        note.text = marks.note
        note.backgroundColor = marks.isOffRoute ? .systemOrange : .systemBackground
        note.textColor = marks.isOffRoute ? .black : .label
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let size = note.intrinsicContentSize
        // Left of the own position: the round buttons are on the right.
        note.frame = CGRect(x: bounds.minX - 8 - size.width, y: bounds.midY - size.height / 2,
                            width: size.width, height: size.height)
        note.layer.cornerRadius = size.height / 2
    }

    /// A label in a capsule.
    private final class NoteLabel: UILabel {
        override init(frame: CGRect) {
            super.init(frame: frame)
            font = .systemFont(ofSize: 15, weight: .bold)
            textAlignment = .center
            clipsToBounds = true
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

        override var intrinsicContentSize: CGSize {
            let text = super.intrinsicContentSize
            return CGSize(width: text.width + 20, height: text.height + 10)
        }
    }
}

/// The map view of the recording: while turned it centres the own position in the lower third of the
/// part nothing lies over (B-377). MapKit centres its camera between the layout margins.
private final class RecordingMKMapView: MKMapView {
    /// Size and margins: when they change, the camera has to be set again.
    struct Frame: Equatable {
        var size: CGSize
        var margins: UIEdgeInsets
    }

    var coveredLeading: CGFloat = 0 {
        didSet { if coveredLeading != oldValue { setNeedsLayout() } }
    }
    var coveredBottom: CGFloat = 0 {
        didSet { if coveredBottom != oldValue { setNeedsLayout() } }
    }
    var lowersCenter = false {
        didSet { if lowersCenter != oldValue { updateMargins() } }
    }
    /// Sets the camera as the view wants it now.
    var placeCamera: () -> Void = {}
    private var lastFrame: Frame?
    /// What was added to the margins; a map has none of its own. Read back they hold the safe area too.
    private var added = NSDirectionalEdgeInsets.zero

    var frameInfo: Frame { Frame(size: bounds.size, margins: layoutMargins) }

    /// The button that brings the own position back and the compass.
    private let controls = UIStackView()
    private var compass: MKCompassButton?
    private var below: [NSLayoutConstraint] = []
    private var left: [NSLayoutConstraint] = []

    /// Adds them at the top right: below the map style button of `RecordingView` (44 pt with 12 pt
    /// margin), or `beside` it, left of it and level with it, where in landscape the clock sits above.
    func addControls(beside: Bool) {
        let compass = MKCompassButton(mapView: self)
        compass.compassVisibility = .adaptive
        self.compass = compass
        controls.addArrangedSubview(MKUserTrackingButton(mapView: self))
        controls.addArrangedSubview(compass)
        controls.spacing = 8
        controls.alignment = .center
        controls.translatesAutoresizingMaskIntoConstraints = false
        addSubview(controls)
        let guide = safeAreaLayoutGuide
        below = [controls.topAnchor.constraint(equalTo: guide.topAnchor, constant: 68),
                 controls.centerXAnchor.constraint(equalTo: guide.trailingAnchor, constant: -34)]
        // The map style button: 12 pt from the edge and about 58 pt wide; its middle 81 pt down.
        left = [controls.centerYAnchor.constraint(equalTo: guide.topAnchor, constant: 81),
                controls.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -78)]
        placeControls(beside: beside)
    }

    func placeControls(beside: Bool) {
        guard let compass, !(beside ? left : below).allSatisfy(\.isActive) else { return }
        NSLayoutConstraint.deactivate(beside ? below : left)
        controls.axis = beside ? .horizontal : .vertical
        // The own position stays next to the map style button; the compass, mostly hidden, further off.
        controls.insertArrangedSubview(compass, at: beside ? 0 : 1)
        NSLayoutConstraint.activate(beside ? left : below)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        updateMargins()
        guard lastFrame != frameInfo else { return }
        let first = lastFrame == nil
        lastFrame = frameInfo
        // Not within the layout pass: setting the camera lays the map out again.
        if !first { DispatchQueue.main.async { [weak self] in self?.placeCamera() } }
    }

    private func updateMargins() {
        var wanted = NSDirectionalEdgeInsets.zero
        // MapKit's legal note stays above what covers the bottom, and the map centres in the rest.
        wanted.bottom = max(0, coveredBottom - safeAreaInsets.bottom)
        if lowersCenter, !bounds.isEmpty {
            let free = bounds.height - safeAreaInsets.top - max(safeAreaInsets.bottom, coveredBottom)
            wanted.top = RecordingPerspective.topMargin(freeHeight: free)
            // The margins count from the safe area; what lies over the map counts from its edge.
            wanted.leading = max(0, coveredLeading - safeAreaInsets.left)
        }
        guard wanted != added else { return }
        added = wanted
        directionalLayoutMargins = wanted
    }
}
