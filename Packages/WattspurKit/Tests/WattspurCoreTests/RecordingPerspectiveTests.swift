import Testing
@testable import WattspurCore

@Suite("2D and 3D map while recording")
struct RecordingPerspectiveTests {
    @Test("A new recording map is flat and north up")
    func plain() {
        let view = RecordingPerspective(headingUp: false, tilted: false)
        #expect(!view.headingUp)
        #expect(!view.tilted)
        #expect(view.pitch == 0)
    }

    @Test("3D tilts the map and turns the direction of travel up")
    func toThreeD() {
        var view = RecordingPerspective(headingUp: false, tilted: false)
        view.toggleTilt()
        #expect(view.tilted)
        #expect(view.headingUp)
        #expect(view.pitch == RecordingPerspective.tilt)
    }

    @Test("Back in 2D the direction of travel stays up")
    func backToTwoD() {
        var view = RecordingPerspective(headingUp: true, tilted: true)
        view.toggleTilt()
        #expect(!view.tilted)
        #expect(view.headingUp)
        #expect(view.pitch == 0)
    }

    @Test("North up is the flat map")
    func northUp() {
        var view = RecordingPerspective(headingUp: true, tilted: true)
        view.toggleHeadingUp()
        #expect(!view.headingUp)
        #expect(!view.tilted)
        view.toggleHeadingUp()
        #expect(view.headingUp)
        #expect(!view.tilted)
    }

    @Test("Stored 3D with north up counts as flat")
    func inconsistentSettings() {
        let view = RecordingPerspective(headingUp: false, tilted: true)
        #expect(!view.tilted)
    }

    @Test("The margin puts the map's centre in the lower third")
    func margin() {
        let height = 600.0
        let top = RecordingPerspective.topMargin(freeHeight: height)
        // MapKit centres between the margins.
        let center = (top + height) / 2
        #expect(abs(center - height * RecordingPerspective.positionShare) < 0.001)
        #expect(center > height * 2 / 3)
        #expect(RecordingPerspective.topMargin(freeHeight: 0) == 0)
    }
}
