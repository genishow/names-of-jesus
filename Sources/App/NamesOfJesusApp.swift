import SwiftUI

@main
struct NamesOfJesusApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .environmentObject(model.settings)
                .environmentObject(model.player)
                .environmentObject(model.store)
        }
    }
}
