import Foundation
import Testing
@testable import WattspurKit
@testable import WattspurCore

@Suite("Calorie model of a rider")
struct CalorieModelRiderTests {
    @Test("while \"with profile\" is not offered, the stored mode counts as \"from work\"")
    func notOffered() {
        #expect(!CalorieMode.withProfileAvailable)
        let model = CalorieModel(mode: .withProfile, rider: nil)
        #expect(!model.usesProfile)
    }
}
