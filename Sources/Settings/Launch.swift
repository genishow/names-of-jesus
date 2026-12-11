import Foundation

/// Switches for the screen tests. A normal launch sets none of them.
enum Launch {
    private static let args = ProcessInfo.processInfo.arguments
    static let isUITest = args.contains("-uiTest")
    /// Starts with empty settings, so first launch is shown.
    static let fresh = args.contains("-uiTestFresh")
    /// Starts as if the full version was bought.
    static let full = args.contains("-uiTestFull")
    /// Starts in the Dawn theme, and in Amharic.
    static let dawn = args.contains("-uiTestDawn")
    static let amharic = args.contains("-uiTestAmharic")
    static let isUnitTest = NSClassFromString("XCTestCase") != nil && !isUITest
}
