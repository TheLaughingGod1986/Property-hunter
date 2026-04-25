import SwiftUI

@main
struct PropertyEngineApp: App {
    @StateObject private var authManager = AuthManager()

    var body: some Scene {
        WindowGroup {
            if authManager.isAuthenticated {
                MainTabView()
                    .environmentObject(authManager)
            } else {
                // Logged-out render path: clean dashboard, no marketing sections.
                // PaywallView is only reachable from SettingsView once authenticated.
                LoggedOutDashboardView()
                    .environmentObject(authManager)
            }
        }
    }
}
