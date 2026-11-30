import Foundation

/// The one switch for App Store–only restrictions.
///
/// `isStore` is compiled in: a build made with `JOBSMITH_APP_STORE` defined is
/// the App Store build. Sideload/TestFlight builds are unaffected. Like
/// `LinkedInFeature.isBuildEnabled`, it never depends on who is running the
/// app, so a reviewer sees exactly what every user of that build sees.
public enum AppStoreBuild {
    public static var isStore: Bool {
        #if JOBSMITH_APP_STORE
        return true
        #else
        return false
        #endif
    }
}

extension HonestyConfig.Level {
    /// The levels the UI may offer. The store build never offers `fabricated`.
    public static var offered: [HonestyConfig.Level] {
        offered(isStore: AppStoreBuild.isStore)
    }

    static func offered(isStore: Bool) -> [HonestyConfig.Level] {
        isStore ? allCases.filter { $0 != .fabricated } : allCases
    }

    /// The level to act on. A stored or synced `fabricated` is clamped to
    /// `embellished` in the store build; the stored value is never rewritten.
    public var effective: HonestyConfig.Level {
        effective(isStore: AppStoreBuild.isStore)
    }

    func effective(isStore: Bool) -> HonestyConfig.Level {
        (isStore && self == .fabricated) ? .embellished : self
    }
}
