import Testing
@testable import WattspurCore

@Suite("Compass")
struct CompassTests {
    @Test("A bearing gives the nearest of eight directions, also beyond a full circle")
    func directions() {
        #expect(Compass(bearing: 0) == .north)
        #expect(Compass(bearing: 22) == .north)
        #expect(Compass(bearing: 23) == .northEast)
        #expect(Compass(bearing: 90) == .east)
        #expect(Compass(bearing: 181) == .south)
        #expect(Compass(bearing: 270) == .west)
        #expect(Compass(bearing: 338) == .north)
        #expect(Compass(bearing: -90) == .west)
        #expect(Compass(bearing: 720 + 135) == .southEast)
    }
}
