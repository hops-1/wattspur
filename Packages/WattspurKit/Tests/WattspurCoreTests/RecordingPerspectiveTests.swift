import Testing
@testable import WattspurCore

@Suite("2D and 3D map while recording")
struct RecordingPerspectiveTests {
    private func perspective(headingUp: Bool, wantsTilt: Bool, canTilt: Bool = true) -> RecordingPerspective {
        RecordingPerspective(headingUp: headingUp, wantsTilt: wantsTilt, canTilt: canTilt)
    }

    @Test("A new recording map is flat and north up")
    func plain() {
        let view = perspective(headingUp: false, wantsTilt: false)
        #expect(!view.headingUp)
        #expect(!view.tilted)
        #expect(view.pitch == 0)
    }

    @Test("3D tilts the map and turns the direction of travel up")
    func toThreeD() {
        var view = perspective(headingUp: false, wantsTilt: false)
        view.toggleTilt()
        #expect(view.tilted)
        #expect(view.headingUp)
        #expect(view.pitch == RecordingPerspective.tilt)
    }

    @Test("Back in 2D the direction of travel stays up")
    func backToTwoD() {
        var view = perspective(headingUp: true, wantsTilt: true)
        view.toggleTilt()
        #expect(!view.tilted)
        #expect(!view.wantsTilt)
        #expect(view.headingUp)
        #expect(view.pitch == 0)
    }

    @Test("North up is the flat map")
    func northUp() {
        var view = perspective(headingUp: true, wantsTilt: true)
        view.toggleHeadingUp()
        #expect(!view.headingUp)
        #expect(!view.tilted)
        view.toggleHeadingUp()
        #expect(view.headingUp)
        #expect(!view.tilted)
    }

    @Test("Stored 3D with north up counts as flat")
    func inconsistentSettings() {
        var view = perspective(headingUp: false, wantsTilt: true)
        #expect(!view.tilted)
        view.toggleTilt()
        #expect(view.tilted)
        #expect(view.headingUp)
    }

    @Test("A map style without 3D shows the map flat and keeps the wish")
    func withoutThreeD() {
        var view = perspective(headingUp: true, wantsTilt: true, canTilt: false)
        #expect(!view.tilted)
        #expect(view.pitch == 0)
        #expect(view.wantsTilt)
        view.toggleTilt()
        #expect(view.wantsTilt)
        #expect(view.headingUp)
        view.toggleHeadingUp()
        #expect(!view.headingUp)
        view.toggleHeadingUp()
        #expect(view.wantsTilt)
        // Back on an Apple map it is 3D again.
        #expect(perspective(headingUp: view.headingUp, wantsTilt: view.wantsTilt).tilted)
    }

    @Test("A map style without 3D does not start it")
    func neverWanted() {
        var view = perspective(headingUp: false, wantsTilt: false, canTilt: false)
        view.toggleTilt()
        view.toggleHeadingUp()
        #expect(view.headingUp)
        #expect(!view.wantsTilt)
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
