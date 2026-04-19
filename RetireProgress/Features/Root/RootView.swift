import SwiftUI
import SwiftData

struct RootView: View {
    @Query private var profiles: [UserProfile]
    @Query private var settings: [PlanningSettings]
    @Query private var assets: [AssetSnapshot]
    
    var body: some View {
        Group {
            if let profile = profiles.first, let planning = settings.first {
                MainTabView(profile: profile, planning: planning, assets: assets)
            } else {
                OnboardingFlowView()
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
    }
}
