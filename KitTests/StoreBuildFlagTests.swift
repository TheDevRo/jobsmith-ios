import XCTest
@testable import JobsmithKit

/// Proves the JOBSMITH_NO_LINKEDIN build flag reaches the JobsmithKit package.
/// The expectation is computed here, so the same test passes in a normal build
/// (feature on) and in a store build (feature off) — and fails if the flag
/// reaches this file but not the package, or the other way round.
final class StoreBuildFlagTests: XCTestCase {
    func testBuildFlagReachesKit() {
        #if JOBSMITH_NO_LINKEDIN
        let expected = false
        #else
        let expected = true
        #endif
        XCTAssertEqual(LinkedInFeature.isBuildEnabled, expected)
    }

    func testAppStoreFlagReachesKit() {
        #if JOBSMITH_APP_STORE
        let expected = true
        #else
        let expected = false
        #endif
        XCTAssertEqual(AppStoreBuild.isStore, expected)
    }

    func testFabricatedDirectiveFollowsBuildFlag() {
        let fabricated = Directives.honestyInstruction(.fabricated)
        let embellished = Directives.honestyInstruction(.embellished)
        let guardFab = Directives.reviseFabricationGuard(.fabricated)
        let guardEmb = Directives.reviseFabricationGuard(.embellished)
        #if JOBSMITH_APP_STORE
        XCTAssertEqual(fabricated, embellished)
        XCTAssertEqual(guardFab, guardEmb)
        XCTAssertFalse(HonestyConfig.Level.offered.contains(.fabricated))
        #else
        XCTAssertNotEqual(fabricated, embellished)
        XCTAssertNotEqual(guardFab, guardEmb)
        XCTAssertTrue(HonestyConfig.Level.offered.contains(.fabricated))
        #endif
    }

    func testClampLogicIndependentOfFlag() {
        XCTAssertEqual(HonestyConfig.Level.fabricated.effective(isStore: true), .embellished)
        XCTAssertEqual(HonestyConfig.Level.fabricated.effective(isStore: false), .fabricated)
        XCTAssertEqual(HonestyConfig.Level.honest.effective(isStore: true), .honest)
        XCTAssertEqual(HonestyConfig.Level.offered(isStore: true).count, 3)
        XCTAssertEqual(HonestyConfig.Level.offered(isStore: false).count, 4)
    }

    func testSyncedFabricatedValueIsNotRewritten() throws {
        let data = Data(#"{"level":"fabricated"}"#.utf8)
        struct Box: Codable { var level: HonestyConfig.Level }
        let box = try JSONDecoder().decode(Box.self, from: data)
        XCTAssertEqual(box.level, .fabricated)
        XCTAssertEqual(box.level.effective(isStore: true), .embellished)
        XCTAssertEqual(box.level, .fabricated)
    }

    func testLinkedInURLIsRejectedOnlyWhenFeatureIsOff() async {
        guard !LinkedInFeature.isBuildEnabled else { return }
        do {
            _ = try await ManualURLFetcher().fetchJob(
                from: "https://www.linkedin.com/jobs/view/123")
            XCTFail("expected linkedInUnsupported")
        } catch let error as ManualURLFetcher.FetchError {
            XCTAssertEqual(error, .linkedInUnsupported)
        } catch {
            XCTFail("unexpected error \(error)")
        }
    }
}
