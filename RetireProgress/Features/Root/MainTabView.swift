import SwiftUI

struct MainTabView: View {
    let profile: UserProfile
    let planning: PlanningSettings
    let assets: [AssetSnapshot]
    
    var body: some View {
        TabView {
            NavigationStack {
                HomeView(profile: profile, planning: planning, assets: assets)
            }
            .tabItem {
                Label("首页", systemImage: "house")
            }
            
            NavigationStack {
                AssetsView(assets: assets)
            }
            .tabItem {
                Label("资金", systemImage: "wallet.pass")
            }
            
            NavigationStack {
                SimulationView(profile: profile, planning: planning, assets: assets)
            }
            .tabItem {
                Label("模拟", systemImage: "slider.horizontal.3")
            }
            
            NavigationStack {
                SettingsView(profile: profile, planning: planning)
            }
            .tabItem {
                Label("设置", systemImage: "gearshape")
            }
        }
        .tint(AppTheme.primary)
    }
}
