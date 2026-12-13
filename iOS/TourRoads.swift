import Foundation
import Network
import Observation
import WattspurCore
import WattspurKit

/// Loads the ways around planned tours when the rider asks (B-417), and says how far a download is.
@MainActor
@Observable
final class TourRoads {
    enum Download: Equatable {
        case loading(done: Int, total: Int)
        case failed(RoadDownload.Failure)
    }

    /// The downloads under way or failed, by tour.
    private(set) var downloads: [UUID: Download] = [:]
    /// Counts up when what is kept changes, so the views read it again.
    private(set) var changes = 0
    /// Without a network the question before navigating is not asked.
    private(set) var isOnline = false
    /// A download is there, e.g. for a navigation already under way.
    @ObservationIgnored var onLoaded: (UUID) -> Void = { _ in }

    @ObservationIgnored let store = RoadDataStore()
    @ObservationIgnored private var tasks: [UUID: Task<Void, Never>] = [:]
    @ObservationIgnored private let monitor = NWPathMonitor()

    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let isOnline = path.status == .satisfied
            Task { @MainActor in self?.isOnline = isOnline }
        }
        monitor.start(queue: .global(qos: .utility))
    }

    func info(for tour: UUID, points: [PlannedTour.Point]) -> RoadDataStore.Info? {
        store.info(for: tour, key: RoadArea.key(of: points))
    }

    func load(_ tour: UUID, points: [PlannedTour.Point]) {
        if case .loading = downloads[tour] { return }
        let area = RoadArea(tour: points)
        downloads[tour] = .loading(done: 0, total: area.tiles.count)
        let store = store
        // The object lives as long as the app; the task lets go of it as it ends.
        tasks[tour] = Task {
            do {
                let roads = try await RoadDownload().roads(in: area) { done, total in
                    await self.progress(tour, done: done, total: total)
                }
                try Task.checkCancellation()
                try await Task.detached { try store.save(roads, for: tour, key: RoadArea.key(of: points)) }.value
                self.finished(tour, failure: nil)
            } catch is CancellationError {
            } catch {
                self.finished(tour, failure: error as? RoadDownload.Failure ?? .server)
            }
        }
    }

    func cancel(_ tour: UUID) {
        tasks[tour]?.cancel()
        tasks[tour] = nil
        downloads[tour] = nil
    }

    func remove(_ tour: UUID) {
        cancel(tour)
        store.remove(tour)
        changes += 1
    }

    private func progress(_ tour: UUID, done: Int, total: Int) {
        guard tasks[tour]?.isCancelled == false else { return }
        downloads[tour] = .loading(done: done, total: total)
    }

    private func finished(_ tour: UUID, failure: RoadDownload.Failure?) {
        tasks[tour] = nil
        downloads[tour] = failure.map(Download.failed)
        changes += 1
        if failure == nil { onLoaded(tour) }
    }
}
