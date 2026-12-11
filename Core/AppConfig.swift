import Foundation

/// The one settings file. Every value the owner may change lives here.
enum AppConfig {
    /// Working name until the owner gives the final one.
    static let appName = "Names of Jesus"
    /// The same placeholder identifier is in project.yml.
    static let bundleIdentifier = "com.geni.namesofjesus"
    /// The one non-consumable product that opens the full version.
    static let fullVersionProductID = "com.geni.namesofjesus.full"
    static let supportEmail = "[support email]"
    /// The web address of the privacy policy. Empty until the owner provides it.
    static let privacyPolicyURL = ""
    static let dataFileName = "names-of-jesus-v10"

    /// Categories open in the free version, by `theme_order`:
    /// His own name, Saviour, Peace hope and joy.
    static let freeCategories: Set<Int> = [1, 3, 7]

    // Repeat time
    static let paceSlow = 2.0
    static let paceNormal = 1.5
    static let paceFast = 1.2
    static let shortestSlot = 2.0
    static let pauseAfterName = 1.0
    static let repeatChoices = [0, 1, 3, 7, 12, 33, 41, 64, 100]
    static let firstRepeatCount = 3
    static let largestRepeatCount = 999

    // Sound
    static let musicStartVolume = 0.25
    static let musicDuckFactor = 0.5
    static let musicFadeIn = 2.0
    static let musicFadeOut = 10.0
    static let musicLoopCrossfade = 1.5
    static let timerChoices = [5, 10, 15, 30, 60]

    // Name of the day
    static let dailyEpoch = (year: 2027, month: 1, day: 1)
    static let dailyMultiplier = 37
    static let dailyModulus = 101
    static let reminderHour = 7
    static let reminderMinute = 0
    static let reminderDaysAhead = 30
    /// The App Store rating is asked once, on this day of prayer.
    static let ratingDay = 3
}
