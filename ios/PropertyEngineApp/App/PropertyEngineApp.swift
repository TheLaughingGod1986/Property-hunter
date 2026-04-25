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
                LoggedOutDashboardView()
                    .environmentObject(authManager)
            }
        }
    }
}
