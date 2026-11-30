import Testing
@testable import WattspurCore

@Suite("Map zoom while recording")
struct RecordingMapZoomTests {
    @Test("The zoom the rider chose is kept")
    func ridersZoom() {
        #expect(RecordingMapZoom.distance(800) == 800)
        #expect(RecordingMapZoom.distance(40_000) == 40_000)
        #expect(!RecordingMapZoom.showsTooMuch(800))
    }

    @Test("A fresh map shows the whole world: back to the standard zoom around the position")
    func freshMap() {
        // MKMapView starts with a region of whole continents, about 20,000 km from the ground.
        #expect(RecordingMapZoom.showsTooMuch(20_000_000))
        #expect(RecordingMapZoom.distance(20_000_000) == RecordingMapZoom.standardDistance)
    }

    @Test("An unknown distance gives the standard zoom")
    func unknown() {
        #expect(RecordingMapZoom.distance(0) == RecordingMapZoom.standardDistance)
        #expect(RecordingMapZoom.distance(-1) == RecordingMapZoom.standardDistance)
        #expect(RecordingMapZoom.distance(.nan) == RecordingMapZoom.standardDistance)
        #expect(RecordingMapZoom.distance(.infinity) == RecordingMapZoom.standardDistance)
    }

    @Test("In 3D the camera comes closer than in 2D for the same zoom")
    func tilted() {
        #expect(RecordingMapZoom.cameraDistance(rider: 1_500, tilted: false) == 1_500)
        #expect(RecordingMapZoom.cameraDistance(rider: 1_500, tilted: true) == 750)
    }

    @Test("Zooming by a gesture changes the rider's zoom")
    func gesture() {
        #expect(RecordingMapZoom.zoomed(1_500, by: 2, tilted: false) == 750)
        #expect(RecordingMapZoom.zoomed(1_500, by: 0.5, tilted: false) == 3_000)
        #expect(RecordingMapZoom.zoomed(1_500, by: 100, tilted: false) == RecordingMapZoom.minimumDistance)
        #expect(RecordingMapZoom.zoomed(1_500, by: 0.001, tilted: false) == RecordingMapZoom.maximumDistance)
        #expect(RecordingMapZoom.zoomed(1_500, by: 0, tilted: false) == 1_500)
    }

    @Test("In 3D the camera never goes so far that the map flattens")
    func tiltedLimit() {
        let far = RecordingMapZoom.cameraDistance(rider: 40_000, tilted: true)
        #expect(far == RecordingMapZoom.maximumTiltedDistance)
        // Zoomed far out in 2D, then in 3D: a pinch in starts from what 3D shows.
        #expect(RecordingMapZoom.zoomed(40_000, by: 2, tilted: true) == 1_000)
        #expect(RecordingMapZoom.zoomed(1_500, by: 0.1, tilted: true) == 2_000)
        // A fresh map still starts from the standard zoom.
        #expect(RecordingMapZoom.cameraDistance(rider: 20_000_000, tilted: true) == 750)
    }
}
