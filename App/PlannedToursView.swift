import SwiftData
import SwiftUI
import UniformTypeIdentifiers
import WattspurKit

/// “Planned Tours” in the sidebar (B-385, design B-371 “Mac”): a table with name, distance, ascent
/// and source, a drop zone for GPX files from komoot, the detail beside it (`PlannedTourDetailView`).
struct PlannedToursView: View {
    @Binding var selection: UUID?
    /// The sport of the sidebar (B-398): only its tours are listed.
    @Binding var sport: Sport

    @Environment(RideLibrary.self) private var sharedLibrary
    @Environment(ImportLog.self) private var importLog
    @Environment(\.undoManager) private var undoManager
    private var library: RideLibrary { sharedLibrary.using(undoManager) }

    @Query(filter: PlannedRoute.listedPredicate, sort: \PlannedRoute.createdAt, order: .reverse)
    private var routes: [PlannedRoute]

    /// Name, length, ascent and, among the vehicles, car or motorcycle (B-399).
    @State private var filter = PlannedTourFilter()
    @State private var showingFilters = false

    private var inSport: [PlannedRoute] { routes.tours(of: sport) }
    private var shown: [PlannedRoute] { filter.resolved(sport: sport).apply(inSport) }

    /// Id and kind of every tour: an import adds one, a new kind (also by ⌘Z or iCloud) moves one.
    private struct Stamp: Equatable {
        var id: UUID
        var kind: BikeKind
    }
    private var stamps: [Stamp] { routes.map { Stamp(id: $0.id, kind: $0.kind) } }

    /// The manual import with its question “Ride or planned tour?” (B-372), as in the ride list.
    @State private var flow = ImportFlow()
    @State private var showingImporter = false
    @State private var isDropTargeted = false
    /// The tours before an import: a new one is selected once it is there.
    @State private var routesBeforeImport: Set<UUID>?
    @State private var renaming: PlannedRoute?
    @State private var newName = ""
    /// The small line in each row, worked out once per tour and not in `body` (rule 16).
    @State private var shapes: [UUID: [CGPoint]] = [:]

    var body: some View {
        VStack(spacing: 0) {
            header
            if inSport.isEmpty {
                empty
            } else if shown.isEmpty {
                noMatches
            } else {
                table
            }
            dropZone
        }
        .overlay {
            if isDropTargeted {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color.accentColor, style: StrokeStyle(lineWidth: 3, dash: [8, 6]))
                    .padding(6)
                    .allowsHitTesting(false)
            }
        }
        .dropDestination(for: URL.self) { urls, _ in
            importFiles(urls)
            return true
        } isTargeted: { isDropTargeted = $0 }
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [GPXExport.contentType],
                      allowsMultipleSelection: true) { result in
            if case .success(let urls) = result { importFiles(urls) }
        }
        .importFlow(flow)
        .alert("Rename Tour", isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
            TextField("Name", text: $newName)
            Button("Rename") {
                if let route = renaming { library.rename(route, to: newName) }
                renaming = nil
            }
            Button("Cancel", role: .cancel) { renaming = nil }
        }
        .onChange(of: stamps, initial: true) { old, new in follow(old, new) }
        .onChange(of: sport) { keepSelectionShown(sport: sport) }
        .onChange(of: filter) { keepSelectionShown(sport: sport) }
        .task(id: routes.map(\.id)) { loadShapes() }
    }

    private var header: some View {
        VStack(spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Planned Tours").font(.title2.bold())
                    Group {
                        if filter.resolved(sport: sport).isActive {
                            Text("\(shown.count) of \(inSport.count) tours")
                        } else {
                            Text("\(inSport.count) tours")
                        }
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
                }
                Spacer(minLength: 8)
                Button("Import GPX…") { showingImporter = true }
            }
            if !inSport.isEmpty { filterRow }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    /// The search by name and the button with the other filters.
    private var filterRow: some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
                TextField("Search tours", text: $filter.text)
                    .textFieldStyle(.plain)
                if !filter.text.isEmpty {
                    Button { filter.text = "" } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text("Clear search"))
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(.quaternary.opacity(0.6), in: Capsule())
            let filtering = filter.resolved(sport: sport).hasFilters
            Button { showingFilters.toggle() } label: {
                Image(systemName: filtering ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                    .font(.title3)
                    .foregroundStyle(filtering ? Color.accentColor : Color.secondary)
            }
            .buttonStyle(.plain)
            .help(Text("Filter"))
            .accessibilityLabel(Text("Filter"))
            .accessibilityValue(Text(filtering ? LocalizedStringKey("On") : LocalizedStringKey("Off")))
            .popover(isPresented: $showingFilters, arrowEdge: .bottom) { filterPanel }
        }
    }

    private var filterPanel: some View {
        VStack(alignment: .leading, spacing: 16) {
            PlannedTourLimitControl(value: .distance, scale: .distance(inSport), limits: $filter.distance)
            if inSport.contains(where: { $0.ascent != nil }) {
                PlannedTourLimitControl(value: .ascent, scale: .ascent(inSport), limits: $filter.ascent)
            }
            if sport == .vehicle {
                Picker("Type", selection: $filter.kind) {
                    Text("All Types").tag(BikeKind?.none)
                    ForEach(PlannedTour.kinds.filter { $0.sport == .vehicle }) { kind in
                        Text(verbatim: PlannedTourKind.name(kind)).tag(BikeKind?.some(kind))
                    }
                }
                .pickerStyle(.segmented)
            }
            HStack {
                Spacer()
                Button("Reset") { filter.reset() }
                    .disabled(!filter.hasFilters)
            }
        }
        .padding(16)
        .frame(width: 300)
    }

    private var noMatches: some View {
        ContentUnavailableView {
            Label("No Matches", systemImage: "magnifyingglass")
        } description: {
            Text("Change the search or the filters.")
        } actions: {
            Button("Show All Tours") { filter = PlannedTourFilter() }
        }
        .frame(maxHeight: .infinity)
    }

    private var table: some View {
        Table(shown, selection: $selection) {
            TableColumn("Name") { route in
                HStack(spacing: 8) {
                    TourShape(points: shapes[route.id] ?? [])
                        .stroke(selection == route.id ? Color.white : PlannedTourColor.line(scheme),
                                style: StrokeStyle(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
                        .frame(width: 20, height: 20)
                        .accessibilityHidden(true)
                    Text(verbatim: route.name).lineLimit(1)
                }
                .help(Text(verbatim: route.name))
            }
            .width(min: 100, ideal: 140)
            TableColumn("Distance") { route in
                Text(verbatim: ValueFormat.distance(route.distance)).monospacedDigit()
            }
            .width(56)
            TableColumn("Ascent") { route in
                Text(verbatim: route.ascent.map { "\($0.formatted()) m" } ?? "–").monospacedDigit()
            }
            .width(52)
            TableColumn("Source") { route in
                Text(verbatim: PlannedTourText.source(route.source))
            }
            .width(52)
        }
        .contextMenu(forSelectionType: UUID.self) { ids in
            if let id = ids.first, ids.count == 1, let route = routes.first(where: { $0.id == id }) {
                Button("Rename…") { startRenaming(route) }
                PlannedTourKindMenu(route: route) { kind in
                    // The list goes with the tour (`follow`).
                    selection = route.id
                    library.setKind(kind, of: route)
                }
                if let file = PlannedTourFile(route: route) {
                    ShareLink(item: file, preview: SharePreview(file.fileName)) {
                        Label("Share GPX", systemImage: "square.and.arrow.up")
                    }
                }
                Divider()
                Button("Move to Trash", role: .destructive) { moveToTrash(route) }
            }
        }
        .onDeleteCommand {
            if let id = selection, let route = routes.first(where: { $0.id == id }) { moveToTrash(route) }
        }
    }

    private var empty: some View {
        ContentUnavailableView {
            Label("No Planned Tours", systemImage: "point.bottomleft.forward.to.point.topright.scurvepath")
        } description: {
            Text("Plan a tour in komoot, export it as GPX and drag the file here.")
        } actions: {
            Button("Import GPX…") { showingImporter = true }
        }
        .frame(maxHeight: .infinity)
    }

    @Environment(\.colorScheme) private var scheme

    /// The dashed field of the design: shows where a file can go.
    private var dropZone: some View {
        Text("Drag GPX files from komoot here")
            .font(.callout)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity)
            .padding(14)
            .background {
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(.separator, style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
            }
            .padding(12)
    }

    // MARK: - Actions

    private func importFiles(_ urls: [URL]) {
        routesBeforeImport = Set(routes.map(\.id))
        flow.start(urls, library: library, record: importLog.record)
    }

    /// After an import the new tour is selected, as a new ride is in the ride list. It and a selected
    /// tour whose kind changed stay in sight: the sidebar goes to their sport, and filters that would
    /// hide them are taken back (B-398).
    private func follow(_ old: [Stamp], _ new: [Stamp]) {
        var target: Stamp?
        if let before = routesBeforeImport, let imported = new.first(where: { !before.contains($0.id) }) {
            routesBeforeImport = nil
            selection = imported.id
            target = imported
        } else if let selected = new.first(where: { $0.id == selection }),
                  old.first(where: { $0.id == selected.id }).map({ $0.kind != selected.kind }) == true {
            target = selected
        }
        guard let target, let route = routes.first(where: { $0.id == target.id }) else {
            keepSelectionShown(sport: sport)
            return
        }
        if !filter.resolved(sport: target.kind.sport).matches(route) { filter = PlannedTourFilter() }
        sport = target.kind.sport
        keepSelectionShown(sport: target.kind.sport)
    }

    /// The selected tour is one of the list; else the first one is.
    private func keepSelectionShown(sport: Sport) {
        let ids = filter.resolved(sport: sport).apply(routes.tours(of: sport)).map(\.id)
        if let id = selection, ids.contains(id) { return }
        selection = ids.first
    }

    private func startRenaming(_ route: PlannedRoute) {
        newName = route.name
        renaming = route
    }

    /// One tour goes to the trash right away; ⌘Z brings it back.
    private func moveToTrash(_ route: PlannedRoute) {
        if selection == route.id { selection = nil }
        library.moveToTrash([route])
    }

    private func loadShapes() {
        var result: [UUID: [CGPoint]] = [:]
        for route in routes {
            result[route.id] = shapes[route.id] ?? TourShape.outline(route.points)
        }
        shapes = result
    }
}

// MARK: - Shared pieces of the list and the detail

/// “Type ▸ Bicycle, Car, Motorcycle” with a check mark (B-398), in the context menu and the detail.
struct PlannedTourKindMenu: View {
    let route: PlannedRoute
    let choose: (BikeKind) -> Void

    var body: some View {
        Picker(selection: Binding(get: { route.kind }, set: { choose($0) })) {
            ForEach(PlannedTour.kinds) { kind in
                Label(PlannedTourKind.name(kind), systemImage: PlannedTourKind.symbol(kind)).tag(kind)
            }
        } label: {
            Text("Change Type")
        }
        .pickerStyle(.menu)
    }
}

/// The words for a tour's source.
enum PlannedTourText {
    static func source(_ source: PlannedTour.Source) -> String {
        switch source {
        case .komoot: "komoot"
        case .gpx: "GPX"
        }
    }

    /// “komoot · 34.0 km · ↑ 630 m · ↓ 630 m”, for a car or motorcycle tour with the kind first.
    static func figures(of route: PlannedRoute) -> String {
        var parts = route.kind.sport == .vehicle ? [PlannedTourKind.name(route.kind)] : []
        parts += [source(route.source), ValueFormat.distance(route.distance)]
        if let ascent = route.ascent { parts.append("↑ \(ascent.formatted()) m") }
        if let descent = route.descent { parts.append("↓ \(descent.formatted()) m") }
        return parts.joined(separator: " · ")
    }
}

/// The line of a tour in a small square, for the rows (design: the route beside the name).
struct TourShape: Shape {
    /// Points from 0 to 1, from `outline(_:)`.
    var points: [CGPoint]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        func spot(_ p: CGPoint) -> CGPoint { CGPoint(x: rect.minX + p.x * rect.width, y: rect.minY + p.y * rect.height) }
        path.move(to: spot(first))
        for point in points.dropFirst() { path.addLine(to: spot(point)) }
        return path
    }

    /// At most 60 points of the line, fitted into 0…1 with the same scale both ways, north up.
    static func outline(_ points: [PlannedTour.Point]) -> [CGPoint] {
        guard points.count > 1 else { return [] }
        let step = max(1, points.count / 60)
        var sample = stride(from: 0, to: points.count, by: step).map { points[$0] }
        if let last = points.last, sample.last != last { sample.append(last) }
        // Longitude shrinks towards the poles; the middle latitude is close enough for a symbol.
        let middle = (sample.map(\.latitude).min()! + sample.map(\.latitude).max()!) / 2
        let scaleX = cos(middle * .pi / 180)
        let xs = sample.map { $0.longitude * scaleX }
        let ys = sample.map { -$0.latitude }
        let minX = xs.min()!, minY = ys.min()!
        let size = max(xs.max()! - minX, ys.max()! - minY, .ulpOfOne)
        let padX = (size - (xs.max()! - minX)) / 2, padY = (size - (ys.max()! - minY)) / 2
        return zip(xs, ys).map { CGPoint(x: ($0 - minX + padX) / size, y: ($1 - minY + padY) / size) }
    }
}

/// The original GPX file of a tour, for “Share GPX” (B-385).
struct PlannedTourFile: Transferable {
    let data: Data
    let fileName: String

    init?(route: PlannedRoute) {
        guard let data = route.sourceData, !data.isEmpty else { return nil }
        self.data = data
        let name = route.sourceFileName.isEmpty ? GPXWriter.fileName(route.name) : route.sourceFileName
        fileName = name.lowercased().hasSuffix(".gpx") ? name : name + ".gpx"
    }

    nonisolated static let gpx = UTType(filenameExtension: "gpx") ?? .xml

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: gpx) { $0.data }
            .suggestedFileName { $0.fileName }
    }
}
