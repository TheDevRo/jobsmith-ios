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
