import Foundation
import Testing
import VitalCore
@testable import Vital

// App-level glue that needs neither HealthKit nor StoreKit. VitalCore's maths has its own suite
// (`swift test` in Packages/VitalCore); these check the seams the app relies on.

struct BrandTests {
    @Test func namesAreNotEmpty() {
        #expect(!Brand.name.isEmpty)
        #expect(!Brand.subtitle.isEmpty)
        #expect(Brand.supportEmail.contains("@"))
    }

    @Test func legalLinksAreSecure() {
        #expect(Brand.privacyPolicyURL.scheme == "https")
        #expect(Brand.termsURL.scheme == "https")
    }
}

struct AppGroupTests {
    @Test func identifierIsAnAppGroup() {
        #expect(AppGroup.identifier.hasPrefix("group."))
        #expect(AppGroup.identifier.hasSuffix(".vital"))
        #expect(!AppGroup.identifier.contains("$("))
    }
}

struct ProductIDTests {
    @Test func catalogueHasThreePlans() {
        let expected: Set<String> = ["vital.pro.annual", "vital.pro.monthly", "vital.pro.annual.offer"]
        #expect(Set(ProductID.all) == expected)
        #expect(ProductID.annual == "vital.pro.annual")
    }
}

struct WidgetSnapshotTests {
    @Test func placeholderRoundTripsThroughJSON() throws {
        let original = WidgetSnapshot.placeholder
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(WidgetSnapshot.self, from: data)
        #expect(decoded.headline == original.headline)
        #expect(decoded.recovery == original.recovery)
        #expect(decoded.effort == original.effort)
    }
}

struct VitalFormatTests {
    @Test func durations() {
        #expect(VitalFormat.duration(minutes: 462) == "7h 42m")
        #expect(VitalFormat.duration(minutes: 45) == "45m")
    }

    @Test func clock() {
        #expect(VitalFormat.clock(minutesSinceMidnight: 1360) == "22:40")
    }

    @Test func signedUsesTrueMinus() {
        #expect(VitalFormat.signed(8) == "+8")
        #expect(VitalFormat.signed(-3) == "\u{2212}3")
    }

    @Test func groupedNumber() {
        #expect(VitalFormat.number(12486) == "12,486")
    }
}

struct BandTests {
    @Test(arguments: zip([100, 67, 66, 34, 33, 0], [Band.thriving, .thriving, .steady, .steady, .low, .low]))
    func recoveryThresholds(score: Int, band: Band) {
        #expect(Band(score: score) == band)
    }
}
