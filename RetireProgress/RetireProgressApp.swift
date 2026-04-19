import SwiftUI
import SwiftData

@main
struct RetireProgressApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [
            UserProfile.self,
            AssetSnapshot.self,
            PlanningSettings.self
        ])
    }
}
